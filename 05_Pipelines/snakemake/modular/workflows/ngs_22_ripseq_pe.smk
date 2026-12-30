# ==============================================================================
# Example config (place in config.yaml)
# ==============================================================================
# input_dir: "01_fastq"
# output_dir: "02_output"
# genome: "~/reference/Mus_musculus/mm10"
# threads: 6

# is_rm_rna: false
# rm_rna_type: "rrna"
# # rrna, ncrna
# library_strand: "unstranded"
# # unstranded, fr_firststrand, fr_secondstrand
# ercc: false

# trim_tool: "trim_galore"
# min_read_len: 36
# max_read_len: 
# adapters: 
# trim_params: 

# align_tool: "star"
# # star, hisat2
# align_params: 

# filter_chrm: false
# remove_dups: true

# callpeak_tool: 
#   - macs2
#   - exomePeak2
# callpeak_control: "input"
# macs_gsize: "mm"
# # hs, mm, 1.3e8
# macs_keepdup: "all"
# macs_qvalue: 0.01
# macs_model: "--nomodel --shift 0 --extsize 150"
# macs_bdg: false

# exomePeak2_genome: "mm10"
# exomePeak2_fragment_length: 100
# exomePeak2_pvalue: 1e-05

# binSize: 10
# normalize: "RPKM"

# count_tool:
#   - featureCounts
#   - htseq
# featurecounts_params: "-B"

# conda_env: "ngstools"
# conda_r_env: "r452"
# ------------------------------------------------------------------------------

# ==============================================================================
# Snakefile: RIP-seq Analysis Pipeline (V1)
# ==============================================================================
# -*- coding: utf-8 -*-
import os
import re
from snakemake.utils import min_version
from snakemake.io import glob_wildcards, expand

min_version("9.6")
shell.executable("/bin/bash")

# ==============================================================================
# 1. VALIDATE CONFIGURATION
# ==============================================================================
configfile: "config.yaml"

# Ensure all necessary parameters are provided in config.yaml
required_keys = ["input_dir", "output_dir", "genome", "conda_env"]

missing = [k for k in required_keys if k not in config]
if missing:
    raise ValueError(
        "Missing config keys: " + ",".join(missing)
    )

INPUT_DIR = os.path.expanduser(config.get("input_dir"))
OUTPUT_DIR = os.path.expanduser(config.get("output_dir"))
GENOME = os.path.expanduser(config.get("genome"))
THREADS = config.get("threads", 6)

LIB_STRAND = config.get("library_strand", "unstranded")
RNA_TYPE = config.get("rm_rna_type") or ''

# ==============================================================================
# 2. SAMPLE DETECTION & DYNAMIC PAIRING
# ==============================================================================
# Extract sample and library IDs from FASTQ files
SAMPLES, ASSAYS = glob_wildcards(
    os.path.join(INPUT_DIR, "{sample}_{assay}_R1.fq.gz")
)

if not SAMPLES:
    raise ValueError(f"No FASTQ files detected in {INPUT_DIR}")

SAMPLE_MAP = {}

for sample, assay in zip(SAMPLES, ASSAYS):
    if sample not in SAMPLE_MAP:
        SAMPLE_MAP[sample] = {"IP": [], "Input": [], "IgG": []}

    assay_lower = assay.lower()
    if "input" in assay_lower:
        SAMPLE_MAP[sample]["Input"].append(assay)
    elif "igg" in assay_lower:
        SAMPLE_MAP[sample]["IgG"].append(assay)
    else:
        SAMPLE_MAP[sample]["IP"].append(assay)

LIB_IDS = [
    f"{sample}_{assay}"
    for sample, assay in zip(SAMPLES, ASSAYS)
]

IP_LIB_IDS = [
    f"{sample}_{assay}"
    for sample, types in SAMPLE_MAP.items()
    for assay in types["IP"]
]

INPUT_LIB_IDS = [
    f"{sample}_{assay}"
    for sample, types in SAMPLE_MAP.items()
    for assay in types["Input"]
]

print(f"\n[RIP-seq Sample Pairing]")
for sample, types in SAMPLE_MAP.items():
    print(f"Sample: {sample}")
    print(f"  Inputs: {types['Input']}")
    print(f"  IgGs:   {types['IgG']}")
    print(f"  IPs:    {types['IP']}")

# ==============================================================================
# 3. RULES DEFINITION
# ==============================================================================
TRIM_TOOL = config.get("trim_tool")
ALIGN_TOOL = config.get("align_tool")

TARGET_FASTQC = expand(
    os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_R1_fastqc.html"), 
    lib_id=LIB_IDS
)

TARGET_PEAKS = []
TARGET_MOTIFS = []
SUPPORTED_CALLPEAK_TOOLS = ["macs2", "macs3", "exomePeak2"]

CALLPEAK_TOOL = config.get("callpeak_tool") or []
if isinstance(CALLPEAK_TOOL, str): 
    CALLPEAK_TOOL = [CALLPEAK_TOOL]

for tool in CALLPEAK_TOOL:
    # tool = tool.strip().lower()
    if tool not in SUPPORTED_CALLPEAK_TOOLS:
        raise ValueError(
            f"Unsupported CALLPEAK_TOOL: '{tool}'. "
            f"Supported tools are {SUPPORTED_CALLPEAK_TOOLS}."
        )
    for ip_lib in IP_LIB_IDS:
        if tool in ["macs2", "macs3"]:
            TARGET_PEAKS.append(os.path.join(
                OUTPUT_DIR, "05_peaks", f"{ip_lib}_peaks.narrowPeak"))
            TARGET_MOTIFS.append(os.path.join(
                OUTPUT_DIR, "06_motif", ip_lib))
        elif tool == "exomePeak2":
            TARGET_PEAKS.append(os.path.join(
                OUTPUT_DIR, "05_exomePeak2", f"{ip_lib}"))

TARGET_BIGWIGS = []

if LIB_STRAND == "unstranded":
    for lib_id in LIB_IDS:
        TARGET_BIGWIGS.append(os.path.join(
            OUTPUT_DIR, "07_bigwig", f"{lib_id}.bw"))
elif LIB_STRAND in ["fr_firststrand", "fr_secondstrand"]:
    for lib_id in LIB_IDS:
        TARGET_BIGWIGS.append(os.path.join(
            OUTPUT_DIR, "07_bigwig", f"{lib_id}_plus.bw"))
        TARGET_BIGWIGS.append(os.path.join(
            OUTPUT_DIR, "07_bigwig", f"{lib_id}_minus.bw"))
else:
    raise ValueError(f"Unrecognized library_layout '{LIB_STRAND}' in config")

TARGET_COUNTS = []
SUPPORTED_COUNT_TOOLS = ["featureCounts", "htseq"]

COUNT_TOOL = config.get("count_tool") or []
if isinstance(COUNT_TOOL, str): 
    COUNT_TOOL = [COUNT_TOOL]

for tool in COUNT_TOOL:
    tool = tool.strip()
    if tool == "featureCounts":
        TARGET_COUNTS.append(os.path.join(
            OUTPUT_DIR, "08_counts", "featureCounts.tsv"))
    elif tool == "htseq":
        TARGET_COUNTS.extend(expand(os.path.join(
            OUTPUT_DIR, "08_counts", "{lib_id}.tsv"), lib_id=INPUT_LIB_IDS))
    else:
        raise ValueError(
            f"Unsupported COUNT_TOOL: '{tool}'. "
            f"Supported tools are {SUPPORTED_COUNT_TOOLS}.")


PIPELINE_TARGETS = (
    [
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        os.path.join(OUTPUT_DIR, "01_stats", "fragment_size.tsv")
    ]
    + TARGET_FASTQC
    + TARGET_PEAKS
    + TARGET_MOTIFS
    + TARGET_BIGWIGS
    + TARGET_COUNTS
)

rule all:
    input:
        PIPELINE_TARGETS,
        os.path.join(OUTPUT_DIR, "multiqc_report.html")

# ------------------------------------------------------------------------------
# Rule: seqkit
# Description: Generate basic statistics for raw FASTQ files.
# ------------------------------------------------------------------------------
include: "../rules/qc/seqkit_ripseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: trim_galore
# Description: Remove adapters and low-quality bases. Processes all libraries.
# ------------------------------------------------------------------------------
if TRIM_TOOL == "trim_galore":
    include: "../rules/trim/trim_galore_chipseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: trimmomatic
# Description: Remove adapters and low-quality bases from reads.
# ------------------------------------------------------------------------------
elif TRIM_TOOL == "trimmomatic":
    include: "../rules/trim/trimmomatic_chipseq_pe_shared.smk"
else:
    raise ValueError(f"Unrecognized trim_tool '{TRIM_TOOL}' in config")

# ------------------------------------------------------------------------------
# Rule: fastqc
# Description: Perform quality control checks on clean reads.
# ------------------------------------------------------------------------------
include: "../rules/qc/fastqc_chipseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: rm_rna_bowtie2
# Description: Remove rRNA reads using Bowtie2 (if enabled)
# ------------------------------------------------------------------------------
include: "../rules/align/rm_rna_bowtie2_ripseq_pe.smk"

# ------------------------------------------------------------------------------
if config.get("is_rm_rna", False):
    READS_R1, READS_R2 = multiext(
        os.path.join(OUTPUT_DIR, "02_clean_remove", "{lib_id}"), 
        "_R1.fq.gz", "_R2.fq.gz")
else:
    READS_R1, READS_R2 = multiext(
        os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}"), 
        "_R1.fq.gz", "_R2.fq.gz")

# ------------------------------------------------------------------------------
# Rule: star_align
# Description: Align cleaned reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/star_align_ripseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: hisat2_align
# Description: Align cleaned reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/hisat2_align_ripseq_pe.smk"

# ------------------------------------------------------------------------------
def get_align_output(wildcards):
    if ALIGN_TOOL == "star":
        return os.path.join(
            OUTPUT_DIR, "03_align", f"{wildcards.lib_id}.Aligned.out.bam")
    elif ALIGN_TOOL == "hisat2":
        return os.path.join(
            OUTPUT_DIR, "03_align", f"{wildcards.lib_id}.bam")
    else:
        raise ValueError(
            f"Unsupported ALIGN_TOOL: {ALIGN_TOOL}. Choose 'star' or 'hisat2'.")

# ------------------------------------------------------------------------------
# Rule: samtools
# Description: Filter by mapQ, remove mitochondrial reads, and sort BAM files.
# ------------------------------------------------------------------------------
include: "../rules/bam/samtools_ripseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: picard
# Description: Mark and remove PCR duplicates conditionally via Picard
# ------------------------------------------------------------------------------
include: "../rules/bam/picard_chipseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: insert_sizes
# Description: Calculate and plot the fragment size distribution.
# ------------------------------------------------------------------------------
include: "../rules/qc/insert_sizes_chipseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: samtools_split
# Description: Splitting bam based on strand specificity
# ------------------------------------------------------------------------------
if ALIGN_TOOL == "hisat2":
    include: "../rules/bam/samtools_split_ripseq_pe.smk"
else:
    include: "../rules/bam/samtools_split_ripseq_pe_alternate.smk"

# ------------------------------------------------------------------------------
# Rule: macs
# Description: Pairs specific IP library with its matching Input BAM.
# ------------------------------------------------------------------------------
if LIB_STRAND in ["fr_firststrand", "fr_secondstrand"]:
    include: "../rules/peaks/macs_ripseq_pe.smk"
else:
    include: "../rules/peaks/macs_ripseq_pe_alternate.smk"

# ------------------------------------------------------------------------------
# Rule: exomePeak2
# Description: Calls meRIP-seq peaks for each IP-Input pair using exomePeak2.
# ------------------------------------------------------------------------------
include: "../rules/peaks/exomePeak2_ripseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: homer
# Description: Perform motif enrichment analysis on peak summits using Homer.
# ------------------------------------------------------------------------------
include: "../rules/motif/homer_ripseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: bamCoverage
# Description: Convert BAM files to normalized BigWig coverage files.
# ------------------------------------------------------------------------------
if LIB_STRAND in ["fr_firststrand", "fr_secondstrand"]:
    include: "../rules/signal/bamCoverage_ripseq_pe.smk"
else:
    include: "../rules/signal/bamCoverage_ripseq_pe_alternate.smk"

# ------------------------------------------------------------------------------
def get_final_counts_input(wildcards):
    if ALIGN_TOOL == "star":
        return os.path.join(
            OUTPUT_DIR, "03_align", f"{wildcards.lib_id}.Aligned.out.bam")
    elif ALIGN_TOOL == "hisat2":
        return os.path.join(
            OUTPUT_DIR, "03_align", f"{wildcards.lib_id}.bam")
    else:
        raise ValueError(f"Unsupported ALIGN_TOOL: {ALIGN_TOOL}")

# ------------------------------------------------------------------------------
# Rule: featureCounts
# Description: Quantify expression using featureCounts.
# ------------------------------------------------------------------------------
include: "../rules/quantification/featureCounts_ripseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: htseq_count
# Description: Quantify expression using HTseq.
# ------------------------------------------------------------------------------
include: "../rules/quantification/htseq_count_ripseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: Run MultiQC to summarize QC and quantification
# ------------------------------------------------------------------------------
include: "../rules/qc/multiqc_chipseq_pe_shared.smk"

# ==============================================================================
# End of pipeline definition
# ==============================================================================