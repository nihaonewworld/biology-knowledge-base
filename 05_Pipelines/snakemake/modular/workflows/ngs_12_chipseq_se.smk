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
# min_read_len: 25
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
# callpeak_control: "input"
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
# Snakefile: ChIP-seq Snakemake Pipeline (V1)
# ==============================================================================
# -*- coding: utf-8 -*-
import os
import re
from snakemake.utils import min_version
from snakemake.io import glob_wildcards, expand

min_version("9.6")
shell.executable("/bin/bash")

# ==============================================================================
# 1. Validate Configuration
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

# ==============================================================================
# 2. SAMPLE DETECTION & DYNAMIC PAIRING
# ==============================================================================
# Extract sample and library IDs from FASTQ files
LIB_IDS, = glob_wildcards(os.path.join(INPUT_DIR, "{lib_id}.fq.gz"))

if not LIB_IDS:
    raise ValueError(f"No FASTQ files detected in {INPUT_DIR}")

# Read control type from config.yaml (default: input, optional: igg)
PREFERRED_CTRL = config.get("callpeak_control", "input").lower()

# Build a mapping dictionary to track IP vs Input/IgG for each biological sample
SAMPLE_MAP = {}

for lib_id in LIB_IDS:
    lib_id_lower = lib_id.lower()
    
    if "input" in lib_id_lower:
        group = re.sub(r'_input$', '', lib_id, flags=re.IGNORECASE)
        if group not in SAMPLE_MAP:
            SAMPLE_MAP[group] = {"IP": [], "Input": [], "IgG": []}
        SAMPLE_MAP[group]["Input"].append(lib_id)
    
    elif "igg" in lib_id_lower:
        group = re.sub(r'_igg$', '', lib_id, flags=re.IGNORECASE)
        if group not in SAMPLE_MAP:
            SAMPLE_MAP[group] = {"IP": [], "Input": [], "IgG": []}
        SAMPLE_MAP[group]["IgG"].append(lib_id)

valid_groups = sorted(SAMPLE_MAP.keys(), key=len, reverse=True)

for lib_id in LIB_IDS:
    lib_id_lower = lib_id.lower()
    
    if "input" not in lib_id_lower and "igg" not in lib_id_lower:
        matched_group = None
        
        for group in valid_groups:
            if lib_id.startswith(group):
                matched_group = group
                break
                
        if matched_group:
            SAMPLE_MAP[matched_group]["IP"].append(lib_id)
        else:
            print(f"Warning: No matching Input/IgG found for IP: {lib_id}")
            fallback_group = re.split(r'_rep\d+', lib_id, flags=re.IGNORECASE)[0]
            if fallback_group not in SAMPLE_MAP:
                SAMPLE_MAP[fallback_group] = {"IP": [], "Input": [], "IgG": []}
            SAMPLE_MAP[fallback_group]["IP"].append(lib_id)

IP_LIB_IDS = []
for group, types in SAMPLE_MAP.items():
    IP_LIB_IDS.extend(types["IP"])

print(f"\n[Sample Pairing] Preferred Control Type: {PREFERRED_CTRL.upper()}")
for group, types in SAMPLE_MAP.items():
    print(f"Group: {group}")
    print(f"  Inputs: {types['Input']}")
    print(f"  IgGs:   {types['IgG']}")
    print(f"  IPs:    {types['IP']}")

# ==============================================================================
# 3. RULES DEFINITION
# ==============================================================================
TRIM_TOOL = config.get("trim_tool")
ALIGN_TOOL = config.get("align_tool")

TARGET_FASTQC = expand(
    os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_fastqc.html"), 
    lib_id=LIB_IDS
)

TARGET_PEAKS = []
TARGET_FRIP = []
TARGET_MOTIFS = []
SUPPORTED_CALLPEAK_TOOLS = ["macs2", "macs3"]

CALLPEAK_TOOL = config.get("callpeak_tool") or []
if isinstance(CALLPEAK_TOOL, str): 
    CALLPEAK_TOOL = [CALLPEAK_TOOL]


for tool in CALLPEAK_TOOL:
    tool = tool.strip().lower()
    if tool not in SUPPORTED_CALLPEAK_TOOLS:
        raise ValueError(
            f"Unsupported CALLPEAK_TOOL: '{tool}'. "
            f"Supported tools are {SUPPORTED_CALLPEAK_TOOLS}."
        )
    for ip_id in IP_LIB_IDS:
        if tool in ["macs2", "macs3"]:
            TARGET_PEAKS.append(os.path.join(
                OUTPUT_DIR, "05_peaks", f"{ip_id}_peaks.narrowPeak"))
            TARGET_FRIP.append(os.path.join(
                OUTPUT_DIR, "05_peaks", f"{ip_id}.frip.txt"))
            TARGET_MOTIFS.append(os.path.join(
                OUTPUT_DIR, "06_motif", ip_id))

PIPELINE_TARGETS = (
    [
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        os.path.join(OUTPUT_DIR, "01_stats", "fragment_size.tsv"),
        os.path.join(OUTPUT_DIR, "01_stats", "fingerprint.tsv"),
        os.path.join(OUTPUT_DIR, "09_count", "bins_10kb.counts.tsv")
    ]
    + TARGET_FASTQC
    + TARGET_PEAKS
    + TARGET_FRIP
    + TARGET_MOTIFS
    + expand(os.path.join(
        OUTPUT_DIR, "07_bigwig", "{lib_id}.bw"), lib_id=LIB_IDS)
    + expand(os.path.join(
        OUTPUT_DIR, "08_deeptools", "{lib_id}.TSS.png"), lib_id=LIB_IDS)
    + expand(os.path.join(
        OUTPUT_DIR, "08_deeptools", "{lib_id}.Genebody.png"), lib_id=LIB_IDS)
)

rule all:
    input:
        PIPELINE_TARGETS,
        os.path.join(OUTPUT_DIR, "multiqc_report.html")

# ------------------------------------------------------------------------------
# Rule: seqkit
# Description: Generate basic statistics for raw FASTQ files.
# ------------------------------------------------------------------------------
include: "../rules/qc/seqkit_chipseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: trim_galore
# Description: Remove adapters and low-quality bases. Processes all libraries.
# ------------------------------------------------------------------------------
if TRIM_TOOL == "trim_galore":
    include: "../rules/trim/trim_galore_chipseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: trimmomatic
# Description: Remove adapters and low-quality bases from reads.
# ------------------------------------------------------------------------------
elif TRIM_TOOL == "trimmomatic":
    include: "../rules/trim/trimmomatic_chipseq_se.smk"
else:
    raise ValueError(f"Unrecognized trim_tool '{TRIM_TOOL}' in config")

# ------------------------------------------------------------------------------
# Rule: fastqc
# Description: Perform quality control checks on clean reads.
# ------------------------------------------------------------------------------
include: "../rules/qc/fastqc_chipseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: bowtie2
# Description: Align paired-end reads to the reference genome.
# Align with high sensitivity, excluding mixed/discordant alignments
# ------------------------------------------------------------------------------
include: "../rules/align/bowtie2_chipseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: bwa
# Description: Align paired-end reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/bwa_chipseq_se.smk"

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
include: "../rules/bam/samtools_chipseq_se.smk"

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
# Rule: fingerprint
# Description: 
# ------------------------------------------------------------------------------
include: "../rules/qc/fingerprint_chipseq_se.smk"

# ------------------------------------------------------------------------------
def get_control_bams(wildcards):
    for group, types in SAMPLE_MAP.items():
        if wildcards.ip_id in types["IP"]:
            if PREFERRED_CTRL == "igg":
                ctrls = types["IgG"] if types["IgG"] else types["Input"]
            else:
                ctrls = types["Input"] if types["Input"] else types["IgG"]
            
            return [os.path.join(OUTPUT_DIR, "04_bam", f"{ctrl}.bam") for ctrl in ctrls]
    return []

# ------------------------------------------------------------------------------
# Rule: macs
# Description: Pairs specific IP library with its matching Input BAM.
# ------------------------------------------------------------------------------
MACS_SAMPLE_PATTERN = "{ip_id}"
MACS_BAM_FORMAT = "BAM"

get_macs_control = get_control_bams

include: "../rules/peaks/macs_chipseq.smk"

# ------------------------------------------------------------------------------
# Rule: frip_score
# Description: Calculate the Fraction of Reads in Peaks (FRiP) score.
# ------------------------------------------------------------------------------
include: "../rules/qc/frip_score_chipseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: homer
# Description: Perform motif enrichment analysis on peak summits using Homer.
# ------------------------------------------------------------------------------
MOTIF_SAMPLE_PATTERN = "{ip_id}"
include: "../rules/motif/homer_summits.smk"

# ------------------------------------------------------------------------------
# Rule: bamCoverage
# Description: Convert BAM files to normalized BigWig coverage files.
# ------------------------------------------------------------------------------
include: "../rules/signal/bamCoverage_chipseq_se.smk"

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
include: "../rules/signal/multiBamSummary_chipseq_se.smk"

# ------------------------------------------------------------------------------
# Rule: multiqc
# Description: Aggregate results from bioinformatics analyses 
#   across many samples into a single report.
# ------------------------------------------------------------------------------
include: "../rules/qc/multiqc_chipseq_pe_shared.smk"

# ==============================================================================
# End of pipeline definition
# ==============================================================================