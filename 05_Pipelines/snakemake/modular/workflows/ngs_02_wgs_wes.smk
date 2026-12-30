"""GATK4 preprocessing for paired-end Illumina WGS and WES."""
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

include: "../rules/gatk4/alignment.smk"
include: "../rules/gatk4/recalibration.smk"
include: "../rules/gatk4/coverage.smk"
if CALL:
    include: "../rules/gatk4/haplotypecaller.smk"
