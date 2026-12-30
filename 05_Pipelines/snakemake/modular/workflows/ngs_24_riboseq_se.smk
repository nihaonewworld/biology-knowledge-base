# ==============================================================================
# Example config (place in config.yaml)
# ==============================================================================
# input_dir: "01_fastq"
# output_dir: "02_output"
# genome: "~/reference/Mus_musculus/mm10"
# threads: 6

# is_rm_rna: true
# rna_type: "ncrna"
# # rrna, ncrna
# library_strand: "unstranded"
# # unstranded, fr_firststrand, fr_secondstrand

# trim_tool: "trim_galore"
# # trim_galore
# min_read_len: 20
# max_read_len: 40
# adapters: 
# trim_params: 

# align_tool: "star"
# # star, hisat2
# align_params: 

# count_tool:
#   - featureCounts
#   - htseq
# featurecounts_params:

# orf_tool:
#   - ribotish
#   - ribotricer

# conda_env: "ngstools"
# ------------------------------------------------------------------------------

# ==============================================================================
# Snakefile: Ribo-seq Analysis Pipeline (V1)
# ==============================================================================

# -*- coding: utf-8 -*-
from snakemake.utils import min_version
min_version("9.6")

import os
from snakemake.io import glob_wildcards, expand

shell.executable("/bin/bash")

# ==============================================================================
# 1. VALIDATE CONFIGURATION
# ==============================================================================
configfile: "config.yaml"

# Ensure all necessary parameters are provided in config.yaml
required_keys = ["input_dir", "output_dir", "genome", "conda_env"]

missing = [k for k in required_keys if k not in config]
if missing:
    raise ValueError("Missing config keys: " + ", ".join(missing))

INPUT_DIR = os.path.expanduser(config.get("input_dir"))
OUTPUT_DIR = os.path.expanduser(config.get("output_dir"))
GENOME = os.path.expanduser(config.get("genome"))
THREADS = config.get("threads", 6)

LIB_STRAND = config.get("library_strand", "unstranded")
RNA_TYPE = config.get("rna_type") or ''

TRIM_TOOL = config.get("trim_tool")
ALIGN_TOOL = config.get("align_tool")
COUNT_TOOL = config.get("count_tool") or []
if isinstance(COUNT_TOOL, str): 
    COUNT_TOOL = [COUNT_TOOL]
ORF_TOOL = config.get("orf_tool", [])
if isinstance(ORF_TOOL, str): 
    ORF_TOOL = [ORF_TOOL]

# ==============================================================================
# 2. SAMPLE DETECTION & DYNAMIC PAIRING
# ==============================================================================
SAMPLES, = glob_wildcards(os.path.join(INPUT_DIR, "{sample}.fq.gz"))

if not SAMPLES:
    raise ValueError(f"No FASTQ files detected in {INPUT_DIR}")
else:
    print("Detected samples:\n" + "\n".join(SAMPLES))

# ==============================================================================
# 3. RULES DEFINITION
# ==============================================================================
TARGET_COUNTS = []
SUPPORTED_COUNT_TOOLS = ["featureCounts", "htseq"]

for tool in COUNT_TOOL:
    tool = tool.strip()
    if tool == "featureCounts":
        TARGET_COUNTS.append(os.path.join(
            OUTPUT_DIR, "04_counts", "featureCounts.tsv"))
    elif tool == "htseq":
        TARGET_COUNTS.extend(expand(os.path.join(
            OUTPUT_DIR, "04_counts", "{sample}.tsv"), sample=SAMPLES))
    else:
        raise ValueError(
            f"Unsupported COUNT_TOOL: '{tool}'. Supported tools are {SUPPORTED_COUNT_TOOLS}.")

TARGET_ORFS = []
SUPPORTED_ORFS_TOOLS = ["ribotish", "ribotricer"]

for tool in ORF_TOOL:
    tool = tool.strip()
    if tool == "ribotish":
        TARGET_ORFS.extend(expand(os.path.join(
            OUTPUT_DIR, "06_ribotish", "{sample}.pred.longest.txt"), sample=SAMPLES))
    elif tool == "ribotricer":
        TARGET_ORFS.extend(expand(os.path.join(
            OUTPUT_DIR, "06_ribotricer", "{sample}_translating_ORFs.tsv"), sample=SAMPLES))
    else:
        raise ValueError(
            f"Unsupported ORF_TOOL: '{tool}'. Supported tools are {SUPPORTED_ORFS_TOOLS}.")

rule all:
    input:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        expand(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_fastqc.html"
            ), sample=SAMPLES),
        TARGET_COUNTS,
        TARGET_ORFS,
        os.path.join(OUTPUT_DIR, "multiqc_report.html")

# ------------------------------------------------------------------------------
# Rule: seqkit
# Description: Generate basic statistics for raw FASTQ files.
# ------------------------------------------------------------------------------
include: "../rules/qc/seqkit_rnaseq_se_shared.smk"

# ------------------------------------------------------------------------------
# Rule: trim_galore
# Description: Remove adapters and low-quality bases. Processes all libraries.
# ------------------------------------------------------------------------------
if TRIM_TOOL == "trim_galore":
    include: "../rules/trim/trim_galore_riboseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: trimmomatic
# Description: Remove adapters and low-quality bases from reads.
# ------------------------------------------------------------------------------
elif TRIM_TOOL == "trimmomatic":
    include: "../rules/trim/trimmomatic_rnaseq_se_shared.smk"

# ------------------------------------------------------------------------------
# Rule: cutadapt
# Description: Remove adapters, low-quality bases and extract UMI from reads.
# ------------------------------------------------------------------------------
# ------------------------------------------------------------------------------
# Rule: fastp
# Description: Remove adapters, low-quality bases and extract UMI from reads.
# ------------------------------------------------------------------------------
else:
    raise ValueError(f"Unrecognized trim_tool '{TRIM_TOOL}' in config")

# ------------------------------------------------------------------------------
# Rule: fastqc
# Description: Perform quality control checks on clean reads.
# ------------------------------------------------------------------------------
include: "../rules/qc/fastqc_rnaseq_se_shared.smk"

# ------------------------------------------------------------------------------
# Rule: rm_rna_bowtie2
# Description: Remove rRNA reads using Bowtie2 (if enabled)
# ------------------------------------------------------------------------------
include: "../rules/align/rm_rna_bowtie2_rnaseq_se_shared.smk"

# ------------------------------------------------------------------------------
if config.get("is_rm_rna", False):
    READS = os.path.join(OUTPUT_DIR, "02_clean_remove", "{sample}.fq.gz")
else:
    READS = os.path.join(OUTPUT_DIR, "02_clean", "{sample}.fq.gz")

# ------------------------------------------------------------------------------
# Rule: star_align
# Description: Align cleaned reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/star_align_riboseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: hisat2_align
# Description: Align cleaned reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/hisat2_align_riboseq_se.smk"

# ------------------------------------------------------------------------------
if ALIGN_TOOL == "star":
    BAMS = expand(os.path.join(
        OUTPUT_DIR, "03_align", "{sample}.Aligned.out.bam"), sample=SAMPLES)
elif ALIGN_TOOL == "hisat2":
    BAMS = expand(os.path.join(
        OUTPUT_DIR, "03_align", "{sample}.bam"), sample=SAMPLES)
else:
    BAMS = expand(os.path.join(
        OUTPUT_DIR, "03_align", "{sample}.Aligned.out.bam"), sample=SAMPLES)

# ------------------------------------------------------------------------------
# Rule: featureCounts
# Description: Quantify expression using featureCounts.
# ------------------------------------------------------------------------------
include: "../rules/quantification/featureCounts_riboseq_se.smk"

# ------------------------------------------------------------------------------
if ALIGN_TOOL == "star":
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{sample}.Aligned.out.bam")
elif ALIGN_TOOL == "hisat2":
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{sample}.bam")
else:
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{sample}.Aligned.out.bam")

# ------------------------------------------------------------------------------
# Rule: htseq_count
# Description: Quantify expression using HTseq.
# ------------------------------------------------------------------------------
include: "../rules/quantification/htseq_count_riboseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: Identify ORFs by Ribo-TISH
# https://github.com/zhpn1024/ribotish
# ------------------------------------------------------------------------------
include: "../rules/quantification/ribotish_riboseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: Identify ORFs by ribotricer
# https://github.com/smithlabcode/ribotricer
# ------------------------------------------------------------------------------
include: "../rules/quantification/ribotricer_riboseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: Run MultiQC to summarize QC and quantification
# ------------------------------------------------------------------------------
include: "../rules/qc/multiqc_riboseq_se.smk"

# ==============================================================================
# End of pipeline definition
# ==============================================================================