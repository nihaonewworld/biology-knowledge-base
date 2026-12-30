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

# filter_chrm: false
# remove_dups: true

# callpeak_tool:
#   - macs2
# #  - seacr
# macs_gsize: "mm"
# # hs, mm, 1.3e8
# macs_keepdup: "all"
# macs_qvalue: 0.01
# macs_model:
# # "--nomodel --shift -100 --extsize 200" # for -f BAM
# macs_bdg: false

# binSize: 10
# normalize: "RPKM"

# conda_env: "ngstools"
# ------------------------------------------------------------------------------

# ==============================================================================
# Snakefile: CUT&Tag, CUT&RUN Snakemake Pipeline (V1)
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
# Extract sample and library IDs from raw FASTQ files
SAMPLES, LIBS = glob_wildcards(
    os.path.join(INPUT_DIR, "{sample}_{lib}_R1.fq.gz"))

if not SAMPLES:
    raise ValueError(f"No FASTQ files detected in {INPUT_DIR}")
else:
    print("Found samples with libraries:")
    for i, (sample, lib) in enumerate(zip(SAMPLES, LIBS), 1):
        print(f"{i}. {sample}: {lib}")

# Build a mapping dictionary to track IP vs Input/IgG for each biological sample
SAMPLE_MAP = {}
for s, l in zip(SAMPLES, LIBS):
    if s not in SAMPLE_MAP:
        SAMPLE_MAP[s] = {"IP": [], "Input": [], "IgG": []}
    if "input" in l.lower() :
        SAMPLE_MAP[s]["Input"].append(l)
    elif "igg" in l.lower() :
        SAMPLE_MAP[s]["IgG"].append(l)
    else:
        SAMPLE_MAP[s]["IP"].append(l)

# Define full library IDs for independent steps
ALL_LIB_IDS = [f"{s}_{l}" for s, l in zip(SAMPLES, LIBS)]

# Define ip library IDs
IP_LIB_IDS = []
for s, types in SAMPLE_MAP.items():
    for l in types["IP"]:
        IP_LIB_IDS.append(f"{s}_{l}")

# ==============================================================================
# 3. RULES DEFINITION
# ==============================================================================
TARGET_FASTQC = []
for lib_id in ALL_LIB_IDS:
    TARGET_FASTQC.append(
        os.path.join(OUTPUT_DIR, "02_clean", f"{lib_id}_R1_fastqc.html"))

TARGET_PEAKS = []
TARGET_FRIP = []
TARGET_MOTIFS = []
SUPPORTED_CALLPEAK_TOOLS = ["macs2", "macs3", "seacr"]

for tool in CALLPEAK_TOOL:
    tool = tool.strip().lower()
    if tool not in SUPPORTED_CALLPEAK_TOOLS:
        raise ValueError(
            f"Unsupported CALLPEAK_TOOL: '{tool}'. "
            f"Supported tools are {SUPPORTED_CALLPEAK_TOOLS}."
        )
    for sample, groups in SAMPLE_MAP.items():
        for ip_lib in groups["IP"]:
            pair_id = f"{sample}_{ip_lib}"
            if tool in ["macs2", "macs3"]:
                TARGET_PEAKS.append(os.path.join(
                    OUTPUT_DIR, "05_peaks", f"{pair_id}_peaks.narrowPeak"))
                TARGET_FRIP.append(os.path.join(
                    OUTPUT_DIR, "05_peaks", f"{pair_id}.frip.txt"))
                TARGET_MOTIFS.append(os.path.join(
                    OUTPUT_DIR, "06_motif", pair_id))
            elif tool == "seacr":
                TARGET_PEAKS.append(os.path.join(
                    OUTPUT_DIR, "05_seacr", f"{pair_id}.stringent.bed"))

rule all:
    input:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        TARGET_FASTQC,
        os.path.join(OUTPUT_DIR, "01_stats", "fragment_size.tsv"),
        os.path.join(OUTPUT_DIR, "01_stats", "fingerprint.tsv"),
        TARGET_PEAKS,
        TARGET_FRIP,
        TARGET_MOTIFS,
        expand(os.path.join(OUTPUT_DIR, "07_bigwig", "{lib_id}.bw"
            ), lib_id=ALL_LIB_IDS),
        expand(os.path.join(OUTPUT_DIR, "08_deeptools", "{lib_id}.TSS.png"
            ), lib_id=IP_LIB_IDS),
        expand(os.path.join(OUTPUT_DIR, "08_deeptools", "{lib_id}.Genebody.png"
            ), lib_id=IP_LIB_IDS),
        os.path.join(OUTPUT_DIR, "09_count", "bins_10kb.counts.tsv"),
        os.path.join(OUTPUT_DIR, "multiqc_report.html")

# ------------------------------------------------------------------------------
# Rule: seqkit
# Description: Generate basic statistics for raw FASTQ files.
# ------------------------------------------------------------------------------
include: "../rules/qc/seqkit_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: trim_galore
# Description: Remove adapters and low-quality bases. Processes all libraries.
# ------------------------------------------------------------------------------
if TRIM_TOOL == "trim_galore":
    include: "../rules/trim/trim_galore_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: trimmomatic
# Description: Remove adapters and low-quality bases from reads.
# ------------------------------------------------------------------------------
elif TRIM_TOOL == "trimmomatic":
    include: "../rules/trim/trimmomatic_cuttag_pe.smk"
else:
    raise ValueError(f"Unrecognized trim_tool '{TRIM_TOOL}' in config")

# ------------------------------------------------------------------------------
# Rule: fastqc
# Description: Perform quality control checks on clean reads.
# ------------------------------------------------------------------------------
include: "../rules/qc/fastqc_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: bowtie2
# Description: Align paired-end reads to the reference genome.
# Align with high sensitivity, excluding mixed/discordant alignments
# ------------------------------------------------------------------------------
include: "../rules/align/bowtie2_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: bwa
# Description: Align paired-end reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/bwa_cuttag_pe.smk"

# ------------------------------------------------------------------------------
if ALIGN_TOOL == "bowtie2":
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{lib_id}.bam")
elif ALIGN_TOOL == "bwa":
    BAM = os.path.join(OUTPUT_DIR, "03_bwa", "{lib_id}.bam")
else:
    BAM = os.path.join(OUTPUT_DIR, "03_align", "{lib_id}.bam")

# ------------------------------------------------------------------------------
# Rule: samtools
# Description: Filter by mapQ, remove mitochondrial reads, and sort BAM files.
# ------------------------------------------------------------------------------
include: "../rules/bam/samtools_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: picard
# Description: Mark and remove PCR duplicates conditionally via Picard
# ------------------------------------------------------------------------------
include: "../rules/bam/picard_chipseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: insert_sizes
# Description: Calculate and plot the fragment size distribution.
# ------------------------------------------------------------------------------
include: "../rules/qc/insert_sizes_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: fingerprint
# Description: 
# ------------------------------------------------------------------------------
include: "../rules/qc/fingerprint_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: macs
# Description: Pairs specific IP library with its matching Input BAM.
# ------------------------------------------------------------------------------
include: "../rules/peaks/macs_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: seacr
# Description: Sparse Enrichment Analysis for CUT&RUN.
# ------------------------------------------------------------------------------
include: "../rules/peaks/seacr_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: frip_score
# Description: Calculate the Fraction of Reads in Peaks (FRiP) score.
# ------------------------------------------------------------------------------
include: "../rules/qc/frip_score_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: homer
# Description: Perform motif enrichment analysis on peak summits using Homer.
# ------------------------------------------------------------------------------
MOTIF_SAMPLE_PATTERN = "{sample}_{ip_lib}"
include: "../rules/motif/homer_summits.smk"

# ------------------------------------------------------------------------------
# Rule: bamCoverage
# Description: Convert BAM files to normalized BigWig coverage files.
# ------------------------------------------------------------------------------
include: "../rules/signal/bamCoverage_chipseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: computeMatrix_TSS
# Description: Calculate bigWig enrichment scores around 
#   Transcription Start Sites (TSS) and plot heatmap.
# ------------------------------------------------------------------------------
include: "../rules/signal/computeMatrix_TSS_chipseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: computeMatrix_Genebody
# Description: Calculate bigWig enrichment across scaled 
#   gene bodies and plot heatmap.
# ------------------------------------------------------------------------------
include: "../rules/signal/computeMatrix_Genebody_chipseq_pe_shared.smk"

# ------------------------------------------------------------------------------
# Rule: multiBamSummary_bins
# Description: Compute read counts across consecutive genomic bins.
# ------------------------------------------------------------------------------
include: "../rules/signal/multiBamSummary_cuttag_pe.smk"

# ------------------------------------------------------------------------------
# Rule: multiqc
# Description: Aggregate results from bioinformatics analyses 
#   across many samples into a single report.
# ------------------------------------------------------------------------------
include: "../rules/qc/multiqc_cuttag_pe.smk"

# ==============================================================================
# End of pipeline definition
# ==============================================================================