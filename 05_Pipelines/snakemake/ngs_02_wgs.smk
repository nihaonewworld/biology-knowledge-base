"""GATK4 preprocessing for paired-end Illumina WGS and WES."""
# Run from the project directory containing config.yaml and samples.tsv:
# snakemake -s /path/to/ngs_02_wgs.smk --cores 8
# Sample sheet columns (tab-separated): sample, unit, library, r1, r2.
# Use one row per read group and the same library ID for lanes of a shared library.
#
# Example config.yaml
# assay: wgs
# samples: samples.tsv
# output_dir: results
# reference: ref/genome.fa
# known_sites:
#   - ref/dbsnp.vcf.gz
#   - ref/known_indels.vcf.gz
# threads: 6
# markdup_mem_mb: 6144
# emit_gvcf: false

# # Required for WES. Supply Picard interval lists for the actual capture design.
# targets: ref/targets.interval_list
# baits: ref/baits.interval_list

import csv
import re
from pathlib import Path
from shlex import join

from snakemake.utils import min_version

min_version("9.6")
configfile: "config.yaml"

MODE = config["assay"].lower()
if MODE not in {"wgs", "wes"}:
    raise ValueError("assay must be wgs or wes")

OUT = str(Path(config["output_dir"]).expanduser())
REF = str(Path(config["reference"]).expanduser())
REF_AUX = [REF + ".fai", str(Path(REF).with_suffix(".dict"))]
KNOWN = config["known_sites"]
if not isinstance(KNOWN, list) or not KNOWN or not all(
    isinstance(site, str) and site.endswith(".vcf.gz") for site in KNOWN
):
    raise ValueError("known_sites must list indexed .vcf.gz resources")
KNOWN = [str(Path(site).expanduser()) for site in KNOWN]
TARGETS = str(Path(config["targets"]).expanduser()) if MODE == "wes" else None
CALL = config.get("emit_gvcf", False)
if not isinstance(CALL, bool):
    raise ValueError("emit_gvcf must be a YAML boolean")

# One row per sequencing unit preserves library identity across lanes.
UNITS = {}
BY_SAMPLE = {}
with Path(config["samples"]).expanduser().open(newline="") as handle:
    reader = csv.DictReader(handle, delimiter="\t")
    fields = {"sample", "unit", "library", "r1", "r2"}
    if not fields.issubset(reader.fieldnames or []):
        raise ValueError(f"Sample sheet requires columns {sorted(fields)}")
    used_reads = set()
    for row in reader:
        sample, unit = row["sample"], row["unit"]
        for field in ("sample", "unit", "library"):
            if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.-]*", row[field] or ""):
                raise ValueError(f"Invalid {field} on sample sheet line {reader.line_num}")
        for field in ("r1", "r2"):
            if not row[field]:
                raise ValueError(f"Missing {field} for {unit}")
            read = Path(row[field]).expanduser().resolve()
            if read in used_reads:
                raise ValueError(f"FASTQ assigned more than once: {read}")
            used_reads.add(read)
            row[field] = str(read)
        if unit in UNITS:
            raise ValueError(f"Duplicate read group ID: {unit}")
        UNITS[unit] = row
        BY_SAMPLE.setdefault(sample, []).append(unit)
if not UNITS:
    raise ValueError("Sample sheet contains no sequencing units")

FINAL = OUT + "/bam/{sample}.bqsr.bam"
METRICS = OUT + "/qc/{sample}." + MODE + ".metrics.txt"
GVCF = OUT + "/gvcf/{sample}.g.vcf.gz"

rule all:
    input:
        expand([FINAL, FINAL + ".bai", METRICS], sample=BY_SAMPLE),
        expand([GVCF, GVCF + ".tbi"], sample=BY_SAMPLE) if CALL else []


# Alignment and duplicate marking

# Coordinate-sort each read group independently before sample-level duplicate marking.
UNIT_BAM = OUT + "/work/units/{unit}.bam"
MARKED = OUT + "/work/{sample}.marked.bam"


def read_group(wc):
    row = UNITS[wc.unit]
    return r"@RG\tID:{unit}\tSM:{sample}\tLB:{library}\tPL:ILLUMINA\tPU:{unit}".format(**row)


rule align_unit:
    input:
        ref=REF,
        index=[REF + ext for ext in (".amb", ".ann", ".bwt", ".pac", ".sa")],
        r1=lambda wc: UNITS[wc.unit]["r1"],
        r2=lambda wc: UNITS[wc.unit]["r2"]
    output:
        temp(UNIT_BAM)
    params:
        rg=read_group,
        bwa_threads=lambda wc, threads: max(1, threads - 1)
    threads: config.get("threads", 6)
    log: OUT + "/logs/align/{unit}.log"
    shell:
        """
        (bwa mem -M -t {params.bwa_threads} -R {params.rg:q} \
            {input.ref:q} {input.r1:q} {input.r2:q} | \
            samtools sort -o {output:q} -) 2> {log:q}
        """


rule mark_duplicates:
    input:
        lambda wc: expand(UNIT_BAM, unit=BY_SAMPLE[wc.sample])
    output:
        bam=temp(MARKED),
        metrics=OUT + "/qc/{sample}.duplicates.txt"
    params:
        inputs=lambda wc, input: join([arg for bam in input for arg in ("-I", bam)])
    log: OUT + "/logs/duplicates/{sample}.log"
    resources: mem_mb=config.get("markdup_mem_mb", 6144)
    shell:
        """
        gatk --java-options "-Xmx$(({resources.mem_mb} * 3 / 4))m" MarkDuplicates \
            {params.inputs} -O {output.bam:q} -M {output.metrics:q} > {log:q} 2>&1
        """


rule index_marked:
    input: MARKED
    output: temp(MARKED + ".bai")
    shell: "samtools index {input:q} {output:q}"

# Base quality score recalibration

# Mask known polymorphic sites when fitting the sequencing error model.
TABLE = OUT + "/bqsr/{sample}.recal.table"


rule base_recalibrator:
    input:
        bam=MARKED, bai=MARKED + ".bai", ref=REF, aux=REF_AUX,
        sites=KNOWN, indexes=[site + ".tbi" for site in KNOWN],
        intervals=[TARGETS] if MODE == "wes" else []
    output: TABLE
    params:
        known=join([arg for site in KNOWN for arg in ("--known-sites", site)]),
        region=join(["-L", TARGETS]) if MODE == "wes" else ""
    log: OUT + "/logs/base_recalibrator/{sample}.log"
    shell:
        """
        gatk BaseRecalibrator -R {input.ref:q} -I {input.bam:q} {params.known} \
            {params.region} -O {output:q} > {log:q} 2>&1
        """


rule apply_bqsr:
    # Recalibrate the complete BAM, including off-target reads from capture libraries.
    input: bam=MARKED, bai=MARKED + ".bai", table=TABLE, ref=REF, aux=REF_AUX
    output: FINAL
    log: OUT + "/logs/apply_bqsr/{sample}.log"
    shell:
        """
        gatk ApplyBQSR -R {input.ref:q} -I {input.bam:q} --bqsr-recal-file {input.table:q} \
            --create-output-bam-index false -O {output:q} > {log:q} 2>&1
        """


rule index_final:
    input: FINAL
    output: FINAL + ".bai"
    shell: "samtools index {input:q} {output:q}"

# Assay-specific coverage metrics

# Use capture-design metrics for exomes and genome-wide coverage metrics for WGS.
if MODE == "wes":
    rule capture_metrics:
        input:
            bam=FINAL, bai=FINAL + ".bai", ref=REF, aux=REF_AUX,
            targets=TARGETS, baits=str(Path(config["baits"]).expanduser())
        output: METRICS
        log: OUT + "/logs/coverage/{sample}.log"
        shell:
            """
            gatk CollectHsMetrics -I {input.bam:q} -R {input.ref:q} \
                --TARGET_INTERVALS {input.targets:q} --BAIT_INTERVALS {input.baits:q} \
                -O {output:q} > {log:q} 2>&1
            """
else:
    rule genome_metrics:
        input: bam=FINAL, bai=FINAL + ".bai", ref=REF, aux=REF_AUX
        output: METRICS
        log: OUT + "/logs/coverage/{sample}.log"
        shell:
            """
            gatk CollectWgsMetrics -I {input.bam:q} -R {input.ref:q} \
                -O {output:q} > {log:q} 2>&1
            """

# Optional germline variant calling

if CALL:
    # Optional diploid germline endpoint; retain the index for joint genotyping.
    rule haplotypecaller:
        input:
            bam=FINAL, bai=FINAL + ".bai", ref=REF, aux=REF_AUX,
            intervals=[TARGETS] if MODE == "wes" else []
        output: gvcf=GVCF, index=GVCF + ".tbi"
        params: region=join(["-L", TARGETS]) if MODE == "wes" else ""
        log: OUT + "/logs/haplotypecaller/{sample}.log"
        shell:
            """
            gatk HaplotypeCaller -R {input.ref:q} -I {input.bam:q} -ERC GVCF \
                {params.region} -O {output.gvcf:q} > {log:q} 2>&1
            """
