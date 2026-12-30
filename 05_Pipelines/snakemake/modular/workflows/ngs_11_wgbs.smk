# ==============================================================================
# Example config (place in config.yaml)
# ==============================================================================
# input_dir: "01_fastq"
# output_dir: "02_output"
# genome: "~/reference/Mus_musculus/mm10"
# threads: 6

# is_rrbs: false

# trim_tool: "trim_galore"
# min_read_len: 36
# max_read_len: 
# adapters: 
# trim_params: 
# trim_NuGEN: false

# align_tool: "bismark"
# # bismark, bsmap
# align_params: 

# remove_dups: true
# output_no_cpg: false

# methylation_filter:
#   min_cov: 5

# conda_env: "ngstools"
# conda_py2: "py2"
# ------------------------------------------------------------------------------

# ==============================================================================
# Snakefile: WGBS / RRBS Snakemake Pipeline (V1)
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

TRIM_TOOL = config.get("trim_tool")
ALIGN_TOOL = config.get("align_tool")

IS_RRBS = config.get("is_rrbs", False)
TRIM_NUGEN = config.get("trim_NuGEN", False)
REMOVE_DUPS = config.get("remove_dups", False)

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
rule all:
    input:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        expand(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R1_fastqc.html"
            ), sample=SAMPLES),
        os.path.join(OUTPUT_DIR, "01_stats", "fragment_size.tsv"),
        expand(os.path.join(
            OUTPUT_DIR, "04_bismark", "{sample}.bismark.cov.gz"
            ), sample=SAMPLES),
        expand(os.path.join(
            OUTPUT_DIR, "04_bismark", "{sample}.CpG_report.merged_CpG_evidence.cov.gz"
            ), sample=SAMPLES),
        expand(os.path.join(
            OUTPUT_DIR, "04_bismark", "{sample}.CHG.gz.bismark.cov.gz"
            ), sample=SAMPLES) if config.get("output_no_cpg", False) else [],
        expand(os.path.join(
            OUTPUT_DIR, "04_bismark", "{sample}.CHH.gz.bismark.cov.gz"
            ), sample=SAMPLES) if config.get("output_no_cpg", False) else [],
        expand(os.path.join(OUTPUT_DIR, "05_bigwig", "{sample}.bw"
            ), sample=SAMPLES),
        expand(os.path.join(OUTPUT_DIR, "06_deeptools", "{sample}.TSS.png"
            ), sample=SAMPLES),
        expand(os.path.join(OUTPUT_DIR, "06_deeptools", "{sample}.Genebody.png"
            ), sample=SAMPLES),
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
    include: "../rules/trim/trim_galore_wgbs.smk"
else:
    raise ValueError(f"Unrecognized trim_tool '{TRIM_TOOL}' in config")

# ------------------------------------------------------------------------------
# Rule: NuMetRRBS
# Description: NuGEN library post-processing, trimming reads.
# ------------------------------------------------------------------------------
if TRIM_NUGEN:
    include: "../rules/trim/NuMetRRBS_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: fastqc
# Description: Perform quality control checks on clean reads.
# ------------------------------------------------------------------------------
include: "../rules/qc/fastqc_wgbs_shared.smk"

# ------------------------------------------------------------------------------
# Rule: Bismark (bowtie2)
# Description: Align paired-end reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/bismark_align_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: bismark_rmdup
# Description: Remove PCR duplicates.
# ------------------------------------------------------------------------------
include: "../rules/methylation/bismark_rmdup_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: insert_sizes
# Description: Calculate and plot the fragment size distribution.
# ------------------------------------------------------------------------------
include: "../rules/qc/insert_sizes_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: bismark_extractor
# Description: methylation extraction.
# ------------------------------------------------------------------------------
include: "../rules/methylation/bismark_extractor_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: bismark_mergeCpG
# Description: CpG aggregation
# ------------------------------------------------------------------------------
include: "../rules/methylation/bismark_mergeCpG_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: bismark_extract_CH
# Description: 
# ------------------------------------------------------------------------------
include: "../rules/methylation/bismark_extract_CHG_wgbs.smk"

include: "../rules/methylation/bismark_extract_CHH_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: bismark_cov_to_bw
# Description: Convert Bismark COV files to BigWig signal files.
# ------------------------------------------------------------------------------
include: "../rules/methylation/bismark_cov_to_bw_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: computeMatrix_TSS
# Description: Calculate bigWig enrichment scores around 
#   Transcription Start Sites (TSS) and plot heatmap.
# ------------------------------------------------------------------------------
include: "../rules/signal/computeMatrix_TSS_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: computeMatrix_Genebody
# Description: Calculate bigWig enrichment across scaled 
#   gene bodies and plot heatmap.
# ------------------------------------------------------------------------------
include: "../rules/signal/computeMatrix_Genebody_wgbs.smk"

# ------------------------------------------------------------------------------
# Rule: multiqc
# Description: Aggregate results from bioinformatics analyses 
#   across many samples into a single report.
# ------------------------------------------------------------------------------
include: "../rules/qc/multiqc_wgbs.smk"

# ==============================================================================
# End of pipeline definition
# ==============================================================================