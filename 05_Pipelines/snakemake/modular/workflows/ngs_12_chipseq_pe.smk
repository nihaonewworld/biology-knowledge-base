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
LIB_IDS = glob_wildcards(
    os.path.join(INPUT_DIR, "{lib_id}_R1.fq.gz")
).lib_id

if not LIB_IDS:
    raise ValueError(f"No FASTQ files detected in {INPUT_DIR}")

# Read control type from config.yaml (default: input, optional: igg)
PREFERRED_CTRL = config.get("callpeak_control", "input").lower()

PATTERN = re.compile(
    r"^(?P<group>.+?)(?:_(?P<rep>rep\d+))?_(?P<marker>[^_]+)$", 
    re.IGNORECASE
)

IP_LIBS = {}
CTRL_LIBS = {}

for lib_id in LIB_IDS:
    m = PATTERN.match(lib_id)

    if not m:
        raise ValueError(
            f"Failed to parse sample name: {lib_id}. "
            f"Please check if it follows [Group]_[repX(optional)]_[Marker]."
        )

    group = m.group("group")
    rep = m.group("rep") or ""
    marker = m.group("marker")

    m_lower = marker.lower()
    if m_lower in ["input", "igg"]:
        CTRL_LIBS[lib_id] = {"group": group, "rep": rep, "type": m_lower}
    else:
        IP_LIBS[lib_id] = {"group": group, "rep": rep, "type": m_lower}

IP_LIB_IDS = list(IP_LIBS.keys())

# Build mapping dictionary: IP -> matched Control BAM file path
IP_TO_CONTROL = {}

for ip_id, ip_meta in IP_LIBS.items():
    group = ip_meta["group"]
    rep = ip_meta["rep"]

    group_ctrls = [
        ctrl_id 
        for ctrl_id, ctrl_meta in CTRL_LIBS.items() 
        if ctrl_meta["group"] == group
    ]

    if not group_ctrls:
        raise ValueError(
            f"No matching {PREFERRED_CTRL.upper()} control found for "
            f"IP sample [{ip_id}] in group: {group}."
        )

    preferred_ctrls = [
        c for c in group_ctrls 
        if CTRL_LIBS[c]["type"] == PREFERRED_CTRL
    ]

    candidate_ctrls = preferred_ctrls if preferred_ctrls else group_ctrls

    matched_ctrl = next(
        (c for c in candidate_ctrls if CTRL_LIBS[c]["rep"] == rep), 
        candidate_ctrls[0]
    )
    
    IP_TO_CONTROL[ip_id] = os.path.join(
        OUTPUT_DIR, "04_bam", f"{matched_ctrl}.bam"
    )

print(f"\n[Sample Pairing] Preferred Control Type: {PREFERRED_CTRL.upper()}")
for ip_id, ctrl_path in IP_TO_CONTROL.items():
    ctrl_id = os.path.splitext(os.path.basename(ctrl_path))[0]
    print(f"  {ip_id}  -->  {ctrl_id}")
print("")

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
TARGET_FRIP = []
TARGET_MOTIFS = []
SUPPORTED_CALLPEAK_TOOLS = ["macs2", "macs3", "resg"]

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
    for ip_lib in IP_LIB_IDS:
        if tool in ["macs2", "macs3"]:
            TARGET_PEAKS.append(os.path.join(
                OUTPUT_DIR, "05_peaks", f"{ip_lib}_peaks.narrowPeak"))
            TARGET_FRIP.append(os.path.join(
                OUTPUT_DIR, "05_peaks", f"{ip_lib}.frip.txt"))
            TARGET_MOTIFS.append(os.path.join(
                OUTPUT_DIR, "06_motif", ip_lib))
        elif tool == "resg":
            pass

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
include: "../rules/qc/seqkit_chipseq_pe.smk"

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
# Rule: bowtie2
# Description: Align paired-end reads to the reference genome.
# Align with high sensitivity, excluding mixed/discordant alignments
# ------------------------------------------------------------------------------
include: "../rules/align/bowtie2_chipseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: bwa
# Description: Align paired-end reads to the reference genome.
# ------------------------------------------------------------------------------
include: "../rules/align/bwa_chipseq_pe.smk"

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
include: "../rules/bam/samtools_chipseq_pe.smk"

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
include: "../rules/qc/fingerprint_chipseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: macs
# Description: Pairs specific IP library with its matching Input BAM.
# ------------------------------------------------------------------------------
MACS_SAMPLE_PATTERN = "{ip_lib}"
MACS_BAM_FORMAT = "BAMPE"

def get_macs_control(wildcards):
    return IP_TO_CONTROL[wildcards.ip_lib]

include: "../rules/peaks/macs_chipseq.smk"

# ------------------------------------------------------------------------------
# Rule: frip_score
# Description: Calculate the Fraction of Reads in Peaks (FRiP) score.
# ------------------------------------------------------------------------------
include: "../rules/qc/frip_score_chipseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: homer
# Description: Perform motif enrichment analysis on peak summits using Homer.
# ------------------------------------------------------------------------------
MOTIF_SAMPLE_PATTERN = "{ip_lib}"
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
include: "../rules/signal/multiBamSummary_chipseq_pe.smk"

# ------------------------------------------------------------------------------
# Rule: multiqc
# Description: Aggregate results from bioinformatics analyses 
#   across many samples into a single report.
# ------------------------------------------------------------------------------
include: "../rules/qc/multiqc_chipseq_pe_shared.smk"

# ==============================================================================
# End of pipeline definition
# ==============================================================================