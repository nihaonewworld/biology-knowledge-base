# ==============================================================================
# Example config (place in config.yaml)
# ==============================================================================
# input_dir: "01_fastq"
# output_dir: "02_output"
# genome: "~/reference/Mus_musculus/mm10"
# blacklist: "~/reference/Database/Blacklist/lists/mm10-blacklist.v2.bed"
# motifs: "~/reference/Database/Motifs/Homer/custom.motifs"
# threads: 6

# trim_tool: "trim_galore"
# min_read_len: 36
# max_read_len: 
# adapters: 
# trim_params: 

# align_tool: "bowtie2"
# # bowtie2, bwa
# align_params: "--very-sensitive"

# filter_chrm: true
# remove_dups: true

# callpeak_tool:
#   - macs2
# #  - hmmratac
# macs_gsize: "mm"
# # hs, mm, 1.3e8
# macs_keepdup: "all"
# macs_qvalue: 0.01
# macs_model:
# # "--nomodel --shift -75 --extsize 150" # for -f BAM
# macs_bdg: false

# binSize: 10
# normalize: "RPKM"

# conda_env: "ngstools"
# ------------------------------------------------------------------------------

# ==============================================================================
# Snakefile: ATAC-seq Snakemake Pipeline (V1)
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
CALLPEAK_TOOL = config.get("callpeak_tool") or []
if isinstance(CALLPEAK_TOOL, str): 
    CALLPEAK_TOOL = [CALLPEAK_TOOL]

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
TARGET_PEAKS = []
TARGET_FRIP = []
TARGET_MOTIFS = []
SUPPORTED_CALLPEAK_TOOLS = ["macs2", "macs3", "hmmratac"]

for tool in CALLPEAK_TOOL:
    tool = tool.strip().lower()
    if tool not in SUPPORTED_CALLPEAK_TOOLS:
        raise ValueError(
            f"Unsupported CALLPEAK_TOOL: '{tool}'. "
            f"Supported tools are {SUPPORTED_CALLPEAK_TOOLS}."
        )
    if tool in ["macs2", "macs3"]:
        TARGET_PEAKS.extend(expand(os.path.join(
            OUTPUT_DIR, "05_peaks", "{sample}_peaks.narrowPeak"
            ), sample=SAMPLES))
        TARGET_FRIP.extend(expand(os.path.join(
            OUTPUT_DIR, "05_peaks", "{sample}.frip.txt"), sample=SAMPLES))
        TARGET_MOTIFS.extend(expand(os.path.join(
            OUTPUT_DIR, "06_motif", "{sample}"), sample=SAMPLES))
    elif tool == "hmmratac":
        TARGET_PEAKS.extend(expand(os.path.join(
            OUTPUT_DIR, "05_hmmratac", "{sample}_accessible_regions.narrowPeak"
            ), sample=SAMPLES))

rule all:
    input:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        expand(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R1_fastqc.html"
            ), sample=SAMPLES),
        os.path.join(OUTPUT_DIR, "01_stats", "fragment_size.tsv"),
        TARGET_PEAKS,
        TARGET_FRIP,
        TARGET_MOTIFS,
        expand(os.path.join(OUTPUT_DIR, "07_bigwig", "{sample}.bw"
            ), sample=SAMPLES),
        expand(os.path.join(OUTPUT_DIR, "08_deeptools", "{sample}.TSS.png"
            ), sample=SAMPLES),
        expand(os.path.join(OUTPUT_DIR, "08_deeptools", "{sample}.Genebody.png"
            ), sample=SAMPLES),
        os.path.join(OUTPUT_DIR, "09_count", "bins_10kb.counts.tsv"),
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
else:
    raise ValueError(f"Unrecognized trim_tool '{TRIM_TOOL}' in config")

# ------------------------------------------------------------------------------
# Rule: fastqc
# Description: Perform quality control checks on clean reads.
# ------------------------------------------------------------------------------
include: "../rules/qc/fastqc_wgbs_shared.smk"

# ------------------------------------------------------------------------------
# Rule: bowtie2
# Description: Align paired-end reads to the reference genome.
# Align with high sensitivity, excluding mixed/discordant alignments
# ------------------------------------------------------------------------------
include: "../rules/align/bowtie2_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: bwa
# Description: Align paired-end reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/bwa_atacseq_pe.smk"

# ------------------------------------------------------------------------------
if ALIGN_TOOL == "bowtie2":
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{sample}.bam")
elif ALIGN_TOOL == "bwa":
    BAM = os.path.join(OUTPUT_DIR, "03_bwa", "{sample}.bam")
else:
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{sample}.bam")

# ------------------------------------------------------------------------------
# Rule: samtools
# Description: Filter by mapQ, remove mitochondrial reads, and sort BAM files.
# ------------------------------------------------------------------------------
include: "../rules/bam/samtools_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: picard
# Description: Mark and remove PCR duplicates conditionally via Picard
# ------------------------------------------------------------------------------
include: "../rules/bam/picard_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: insert_sizes
# Description: Calculate and plot the fragment size distribution.
# ------------------------------------------------------------------------------
include: "../rules/qc/insert_sizes_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: macs
# Description: Call enrichment peaks (protein-DNA binding sites or open chromatin)
#              from IP library BAM file using MACS3 callpeak algorithm.
# ------------------------------------------------------------------------------
include: "../rules/peaks/macs_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: hmmratac
# Description: Call high-confidence accessible regions (peaks) from ATAC-seq 
#              paired-end BAM using the MACS3 HMMRATAC unsupervised model.
# Developer Note: Explicitly exports thread limits to prevent underlying math 
#                 libraries (OpenMP/MKL/OpenBLAS) from dominating all CPU cores.
# ------------------------------------------------------------------------------
include: "../rules/peaks/hmmratac_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: frip_score
# Description: Calculate the Fraction of Reads in Peaks (FRiP) score.
# ------------------------------------------------------------------------------
include: "../rules/qc/frip_score_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: homer
# Description: Perform motif enrichment analysis on peak summits using Homer.
# ------------------------------------------------------------------------------
MOTIF_SAMPLE_PATTERN = "{sample}"
include: "../rules/motif/homer_summits.smk"

# ------------------------------------------------------------------------------
# Rule: bamCoverage
# Description: Convert BAM files to normalized BigWig coverage files.
# ------------------------------------------------------------------------------
include: "../rules/signal/bamCoverage_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: computeMatrix_TSS
# Description: Calculate bigWig enrichment scores around 
#   Transcription Start Sites (TSS) and plot heatmap.
# ------------------------------------------------------------------------------
include: "../rules/signal/computeMatrix_TSS_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: computeMatrix_Genebody
# Description: Calculate bigWig enrichment across scaled 
#   gene bodies and plot heatmap.
# ------------------------------------------------------------------------------
include: "../rules/signal/computeMatrix_Genebody_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: multiBamSummary_bins
# Description: Compute read counts across consecutive genomic bins.
# ------------------------------------------------------------------------------
include: "../rules/signal/multiBamSummary_atacseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: multiqc
# Description: Aggregate results from bioinformatics analyses 
#   across many samples into a single report.
# ------------------------------------------------------------------------------
include: "../rules/qc/multiqc_atacseq_pe.smk"

# ==============================================================================
# End of pipeline definition
# ==============================================================================
