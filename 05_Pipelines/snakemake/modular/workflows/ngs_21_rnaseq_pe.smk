# ==============================================================================
# Example config (place in config.yaml)
# ==============================================================================
# input_dir: "01_fastq"
# output_dir: "02_output"
# genome: "~/reference/Mus_musculus/mm10"
# threads: 6

# is_rm_rna: false
# rna_type: "rrna"
# # rrna, ncrna
# library_strand: "unstranded"
# # unstranded, fr_firststrand, fr_secondstrand
# ercc: false

# trim_tool: "trim_galore"
# # trimmomatic, trim_galore, cutadapt, fastp
# min_read_len: 36
# max_read_len: 
# adapters: 
# trim_params: 

# align_tool: "star"
# # star, hisat2
# align_params: 

# count_tool:
#   - featureCounts
#   - htseq
# count_params: "-B"

# quant_tool: 
#   - salmon
#   - kallisto

# denovo_tool:
# # stringtie

# conda_env: "ngstools"
# ------------------------------------------------------------------------------

# ==============================================================================
# Snakefile: RNA-seq and Polysome-seq Analysis Pipeline (V1)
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
QUANT_TOOL = config.get("quant_tool") or []
if isinstance(QUANT_TOOL, str): 
    QUANT_TOOL = [QUANT_TOOL]

DENOVO_TOOL = config.get("denovo_tool")

# ==============================================================================
# 2. SAMPLE DETECTION & DYNAMIC PAIRING
# ==============================================================================
SAMPLES, = glob_wildcards(os.path.join(INPUT_DIR, "{sample}_R1.fq.gz"))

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

TARGET_QUANT = []
SUPPORTED_TOOLS = ["salmon", "kallisto"]

for tool in QUANT_TOOL:
    tool = tool.strip()
    if tool in SUPPORTED_TOOLS:
        TARGET_QUANT.extend(
            expand(os.path.join(OUTPUT_DIR, f"05_{tool}", "{sample}"
                ), sample=SAMPLES))
    else:
        raise ValueError(
            f"Unsupported QUANT_TOOL: {tool}. Supported tools are {SUPPORTED_TOOLS}.")

TARGET_DENOVO = []
if DENOVO_TOOL == "stringtie":
    TARGET_DENOVO = expand(os.path.join(
        OUTPUT_DIR, "07_stringtie", "{sample}"), sample=SAMPLES)
elif DENOVO_TOOL is not None:
    raise ValueError(f"Unsupported DENOVO_TOOL: {DENOVO_TOOL}.")

rule all:
    input:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        expand(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R1_fastqc.html"
            ), sample=SAMPLES),
        TARGET_COUNTS,
        TARGET_QUANT,
        TARGET_DENOVO,
        os.path.join(OUTPUT_DIR, "multiqc_report.html")

# ------------------------------------------------------------------------------
# Rule: seqkit
# Description: Generate basic statistics for raw FASTQ files.
# ------------------------------------------------------------------------------
include: "../rules/qc/seqkit_wgbs_shared.smk"

# ------------------------------------------------------------------------------
# Rule: trim_galore
# Description: Remove adapters and low-quality bases. Processes all libraries.
# ------------------------------------------------------------------------------
if TRIM_TOOL == "trim_galore":
    include: "../rules/trim/trim_galore_atacseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: trimmomatic
# Description: Remove adapters and low-quality bases from reads.
# ------------------------------------------------------------------------------
elif TRIM_TOOL == "trimmomatic":
    include: "../rules/trim/trimmomatic_atacseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: cutadapt
# Description: Remove adapters, low-quality bases and extract UMI from reads.
# ------------------------------------------------------------------------------
elif TRIM_TOOL == "cutadapt":
    include: "../rules/trim/cutadapt_rnaseq_pe.smk"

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
include: "../rules/qc/fastqc_wgbs_shared.smk"

# ------------------------------------------------------------------------------
# Rule: rm_rna_bowtie2
# Description: Remove rRNA reads using Bowtie2 (if enabled)
# ------------------------------------------------------------------------------
include: "../rules/align/rm_rna_bowtie2_rnaseq_pe.smk"

# ------------------------------------------------------------------------------
if config.get("is_rm_rna", False):
    READS_R1, READS_R2 = multiext(
        os.path.join(OUTPUT_DIR, "02_clean_remove", "{sample}"), 
        "_R1.fq.gz", "_R2.fq.gz")
else:
    READS_R1, READS_R2 = multiext(
        os.path.join(OUTPUT_DIR, "02_clean", "{sample}"), 
        "_R1.fq.gz", "_R2.fq.gz")

# ------------------------------------------------------------------------------
# Rule: star_align
# Description: Align cleaned reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/star_align_rnaseq_pe.smk"
# --genomeLoad LoadAndRemove 

# ------------------------------------------------------------------------------
# Rule: hisat2_align
# Description: Align cleaned reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/hisat2_align_rnaseq_pe.smk"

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
include: "../rules/quantification/featureCounts_rnaseq_pe.smk"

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
include: "../rules/quantification/htseq_count_rnaseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: salmon
# Description: Quantify transcript abundance using Salmon.
# Salmon automatically detects strand specificity by default
# ------------------------------------------------------------------------------
include: "../rules/quantification/salmon_rnaseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: kallisto
# Description: Quantify transcript abundance usingc Kallisto.
# ------------------------------------------------------------------------------
include: "../rules/quantification/kallisto_rnaseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: Assemble transcripts and estimate abundances using StringTie
# ------------------------------------------------------------------------------
if ALIGN_TOOL == "star":
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{sample}.Aligned.out.bam")
elif ALIGN_TOOL == "hisat2":
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{sample}.bam")
else:
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{sample}.bam")

include: "../rules/quantification/stringtie_rnaseq_pe_shared.smk"

include: "../rules/quantification/stringtie_merge_rnaseq_pe_shared.smk"

include: "../rules/quantification/stringtie_count_rnaseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: Run MultiQC to summarize QC and quantification
# ------------------------------------------------------------------------------
include: "../rules/qc/multiqc_rnaseq_pe.smk"

# ==============================================================================
# End of pipeline definition
# ==============================================================================