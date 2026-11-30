---
Title: RNA-Binding Protein
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2021-01-15
Modified: 2026-11-21
Tags:
  - RIP-seq
  - CLIP-seq
  - ARTR-seq
---
# 1. Introduction

> **RNA-binding proteins (RBPs)** are a vast and diverse class of proteins that interact with various RNA species through specific **RNA-binding domains (RBDs)**—such as the RNA Recognition Motif (RRM), KH domain, or Zinc fingers. These proteins typically assemble with RNAs into **ribonucleoprotein (RNP) complexes**, serving as the primary executors of **post-transcriptional regulation**. RBPs govern every stage of the RNA "life cycle," including alternative splicing, nuclear export, subcellular localization, stability (decay), and translation efficiency. By dynamically sensing cellular signals, RBPs integrate gene expression programs to maintain homeostasis; consequently, their dysregulation is frequently linked to cancer, neurodegeneration, and metabolic disorders.

# 2. Experimental Design
## 2.1 Library Strategy

### a). RIP-seq

> RIP-seq (RNA immunoprecipitation sequencing) is a robust high-throughput technique used to identify RNA molecules associated with a specific RNA-binding protein (RBP) or ribonucleoprotein (RNP) complex. The method is based on immunoprecipitation using a protein-specific antibody to isolate the target protein together with its bound RNA from cell lysates. The workflow typically involves cell lysis, immunoprecipitation of protein–RNA complexes, protein digestion, RNA purification, and subsequent sequencing. A key feature of RIP-seq is its ability to capture physiologically relevant RNA–protein interactions in a transcriptome-wide context.

<figure style="text-align: center; margin: 2rem 0;">
    <img 
        src="https://ncdnadayblog.org/wp-content/uploads/2024/11/image-23.png" 
        alt="RIP-Seq Experimental Process workflow diagram"
        style="max-width: 100%; height: auto; border-radius: 4px; background: white;"
        loading="lazy"
    >
    <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
        <strong>Figure.</strong> RIP-Seq Experimental Process. 
        Adapted from <a href="https://ncdnadayblog.org" target="_blank" rel="noopener noreferrer">NCDNA Day Blog</a> (created using BioRender).
    </figcaption>
</figure>

### b). CLIP-seq

> CLIP-seq (Cross-linking Immunoprecipitation sequencing), also known as HITS-CLIP, is a powerful technique designed to map the precise, single-nucleotide binding sites of RNA-binding proteins (RBPs) across the transcriptome. Its principle hinges on the use of UV cross-linking (typically at 254 nm) to create irreversible covalent bonds between RBPs and their cognate RNA targets that are in direct physical contact. The workflow involves UV irradiation of live cells, partial RNA digestion (to narrow down the binding site), immunoprecipitation of the RBP-RNA complex, and the use of Proteinase K to leave a small "peptide scar" at the cross-link site. During reverse transcription, this scar often induces mutations or truncations, which serve as diagnostic markers for the exact binding location. Its defining characteristic is the ability to eliminate non-specific "background" interactions (thanks to the stringent washing allowed by covalent bonds) and provide unparalleled spatial resolution.
> 
> -Types
> 	1. eCLIP
> 	2. iCLIP
> 
> - Procedure
> 	1. UV Crosslinking: Exposing cells to UV forms permanent covalent bonds between RBPs and their target RNA molecules.
> 	2. Cell Lysis: After crosslinking, the cells are lysed to release the RNA-protein complexes.
> 	3. RNA Fragmentation: The sample is then treated with limited amounts of RNases to fragment the RNA into smaller pieces. Fragmentation is performed to create RNA fragments of manageable size for later steps in the workflow.
> 	4. Immunoprecipitation
> 	5. RNA Isolation
> 	6. Sequencing

### c). ARTR-seq

> ARTR-seq (Antibody-paired Reverse Transcription sequencing) is an innovative, high-sensitivity method designed to map the binding landscapes of RNA-binding proteins (RBPs) across the transcriptome. Its principle leverages an antibody-nucleic acid conjugate (an antibody "paired" with a DNA primer) to initiate in situ reverse transcription specifically on the RNA fragments associated with the target RBP. The workflow involves fixing cells with formaldehyde or UV, permeabilization, and incubating with a DNA-labeled antibody; this primer then guides the synthesis of cDNA directly from the bound RNA, which is then amplified for sequencing. The defining characteristic of ARTR-seq is its exceptional sensitivity and low input requirement, allowing researchers to generate high-quality RBP-binding profiles from as few as 1,000 cells—a feat traditionally difficult for standard CLIP-seq or RIP-seq protocols.
> 
> - Xiao, Y., Chen, YM., Zou, Z. _et al._ Profiling of RNA-binding protein binding sites by in situ reverse transcription-based sequencing. _Nat Methods_ **21**, 247–258 (2024). https://doi.org/10.1038/s41592-023-02146-w.
> - ARTR-seq for determining RNA-binding protein target sites through in situ reverse transcription. _Nat Methods_ **21**, 164–165 (2024). https://doi.org/10.1038/s41592-023-02147-9

<figure style="text-align: center; margin: 2rem 0;">
    <img 
        src="../99_Assets/images/Scheme_of_ARTR-seq.png" 
        alt="Scheme of ARTR-seq workflow and methodology"
        style="max-width: 100%; height: auto; border-radius: 4px; background: white;"
        loading="lazy"
    >
    <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
        <strong>Figure.</strong> Scheme of ARTR-seq (Xiao, Y., <em>Nat Methods</em>, 2024).
    </figcaption>
</figure>

### Others

> 1. tRIP-seq
> 	- The targeted RNA immunoprecipitation sequencing (tRIP-seq) method can detect protein-RNA interaction sites in thousands of cells. tRIP-seq's high sensitivity enables the identification of protein–RNA interactions at functional subcellular levels.
> 2. LACE-seq
> 	- The LACE-seq method is used to identify RNA networks regulated by RBPs at or near the single-oocyte level. This method couples RBP-mediated reverse transcription termination with the linear amplification of complementary DNA ends and sequencing.
> 3. RT&Tag
> 	- Reverse Transcribe and Tagment (RT&Tag) involves targeting RNAs associated with a chromatin epitope using an antibody, followed by a protein A-Tn5 transposome. Localized reverse transcription creates RNA/cDNA hybrids that are then tagged by Tn5 transposases for subsequent sequencing.
> 4. MAPIT-seq
> 	- Modification added to RBP interacting transcript-sequencing (MAPIT-seq), which uses an antibody-directed editing strategy to map genome-wide in situ RBP–RNA interactions and gene expression concurrently.

---
# 3. Upstream Processing

## 3.1 RIP-seq Pipeline

### 3.1.1 Alignment

#### a). [STAR](https://github.com/alexdobin/STAR)

```shell
# Paired-end sequencing
STAR --runThreadN {threads} --genomeDir {input.index} \
	--readFilesCommand zcat --readFilesIn {input.fq1} {input.fq2} \
	--outSAMtype BAM Unsorted --outSAMattributes All \
	--outFileNamePrefix {params.prefix}.
```

#### b). [HISAT2](https://daehwankimlab.github.io/hisat2)

```shell
# Paired-end sequencing
hisat2 -p {threads} -x {input.index} -1 {input.fq1} -2 {input.fq2} \
	--new-summary --summary-file {output.summary} | \
	samtools sort -@ {threads} -n -O bam -o {output.bam}

# --rna-strandness <RF|FR>
```

### 3.1.2 Post-alignment Processing

#### 1). Remove PCR Duplicates (Optional)

```shell
# bam sorting by coordinate (recommend)
samtools sort -@ {threads} {input.bam} -o {output.sorted.bam}
picard MarkDuplicates --REMOVE_DUPLICATES true -M {output.rmdupstat} \
	-I {input.sorted.bam} -O {output.rmdup.bam}

# bam sorting by query name
samtools fixmate -@ 1 -m -u {input.bam} - | \
	samtools sort -@ 2 -u - | \
	samtools markdup -@ 1 -r -f {output.rmdupstat} - {output.bam}

sambamba view -t {threads} -f bam \
	-F "[XS] == null and not unmapped and not duplicate" \
	{input.bam} > {output.rmdup_bam}
# [XS] == null:		filtered out multimappers for Bowtie2 result
# not unmapped:		filtered out unmapped reads
# not duplicate:	filtered out duplicates reads
sambamba markdup -t {threads} -r {input.bam} {output.rmdup_bam}
```

```shell
# Remove PCR duplicates by UMI
umi_tools dedup --method unique -I {input.bam} -S {output.rmdup.bam} \
	--temp-dir {params.temp} --output-stats {output.stats.dir} -L {log}
```

#### 2). Filter Unique Mappings

```shell
# Keep uniquely mapped reads
samtools view -@ 1 -h -u -q 30 -f 2 -F 256 {input.bam} | \
	samtools sort -@ 2 -o {output.bam}
```

#### 3). Strand-Specific Separation (Optional)

```shell
# Using XS-tag based splitting method (Hisat2)
samtools view -h {input.rmdup_bam} | \
	tee >(awk '/^@/ || /XS:A:\\+/' | \
	samtools view -bS - | \
	samtools sort -@ {threads} -o {output.plus_bam}) | \
	awk '/^@/ || /XS:A:\\-/' | \
	samtools view -bS - | \
	samtools sort -@ {threads} -o {output.minus_bam}

# Using FLAG-based splitting method (STAR)
samtools merge -u - \
	<(samtools view -@ {threads} -b -f 80 {input.rmdup_bam}) \
	<(samtools view -@ {threads} -b -f 128 -F 16 {input.rmdup_bam}) | \
	samtools sort -@ {threads} -o {output.plus_bam}
samtools merge -u - \
	<(samtools view -@ {threads} -b -f 64 -F 16 {input.rmdup_bam}) \
	<(samtools view -@ {threads} -b -f 144 {input.rmdup_bam}) | \
	samtools sort -@ {threads} -o {output.minus_bam}

# ARTR-seq
samtools view -@ 1 -F 16 {input.bam} -b -o {output.fwd.bam}
samtools view -@ 1 -f 16 {input.bam} -b -o {output.rev.bam}
```

### 3.1.3 Peaks Calling

#### a). [MACS](https://github.com/macs3-project/MACS)

```shell
# Unstranded Library
macs2 callpeak -f BAM --nomodel -g 1.3e8 --keep-dup all \
	--extsize 150 -q 0.05 --cutoff-analysis \
	-t {input.ip.bam} -c {input.input.bam} \
	-n {params.sample} --outdir {params.dir}
```

```shell
# Strand-specific library
macs2 callpeak -f BAM --nomodel -g 1.3e8 --keep-dup all \
	--extsize 150 -q 0.05 --cutoff-analysis \
	-t {input.ip_bam[0]} -c {input.input_bam[0]} \
	-n {wildcards.sample}_plus --outdir {params.output_dir}
macs2 callpeak -f BAM --nomodel -g 1.3e8 --keep-dup 1 \
	--extsize 150 -q 0.05 --cutoff-analysis \
	-t {input.ip_bam[1]} -c {input.input_bam[1]} \
	-n {wildcards.sample}_minus --outdir {params.output_dir}

cat <(awk 'BEGIN {{OFS="\t"}} {{ $6="+"; print }}' {sample}_plus_peaks.narrowPeak) \
	<(awk 'BEGIN {{OFS="\t"}} {{ $6="-"; print }}' {sample}_minus_peaks.narrowPeak) \
	> {output.peaks}
cat <(awk 'BEGIN {{OFS="\t"}} {{ $6="+"; print }}' {sample}_plus_summits.bed) \
	<(awk 'BEGIN {{OFS="\t"}} {{ $6="-"; print }}' {sample}_minus_summits.bed) \
	> {output.summits}
```

#### b). [exomePeak2](https://github.com/ZW-xjtlu/exomePeak2)

```R
library(exomePeak2)
exomePeak2(
    bam_ip = ip.bam, 
    bam_input = input.bam, 
    paired_end = TRUE, 
    library_type = "1st_strand", 
    genome = "hg38", 
    gff_dir = gtf, 
    save_dir = output, 
    p_cutoff = 1e-5, 
    log2FC_cutoff = 1, 
    parallel = threads
)
```

#### c). [MeTPeak](https://github.com/compgenomics/MeTPeak)

```R
library(MeTPeak)
metpeak(
    GENE_ANNO_GTF = gtf, 
    EXPERIMENT_NAME = sample_id, 
    IP_BAM = ip.bam, 
    INPUT_BAM = input.bam, 
    PEAK_CUTOFF_FDR = 0.05, 
    FOLD_ENRICHMENT = 1, 
    FRAGMENT_LENGTH = 150
)
```

## 3.2 ARTR-seq Pipeline

> [ARTR-seq pipeline](https://github.com/mingming-cgz/ARTR-seq)

```shell
# Paired-end sequencing

# Trim adapters and low-quality bases using Cutadapt
cutadapt -j {threads} --nextseq-trim=20 --action=trim \
	-a AGATCGGAAGAGCACACGTCTGAACTCCAG -A AGATCGGAAGAGCGTCGTGTAGGGAAAGAG \
	-o {output.fq1} -p {output.fq2} {input.fq1} {input.fq2}

# Additional quality trimming, length filtering, and read renaming
cutadapt -j {threads} -q 20 -m 20 --action=trim \
	-u 8 -u -4 -U -8 -U 4 --rename='{id}_{r1.cut_prefix} {comment}' \
	-o {output.fq1} -p {output.fq2} {input.fq1} {input.fq2}

# Align reads to the reference genome using STAR
STAR --runMode alignReads --runThreadN {threads} --genomeDir {input.index} \
	--readFilesIn {input.fq1} {input.fq2} --readFilesCommand zcat \
	--outSAMattributes All --outSAMtype BAM SortedByCoordinate \
	--alignMatesGapMax 15000 --outFilterMultimapNmax 1 \
	--outFilterScoreMin 10 --outFilterMatchNmin 24 \
	--alignEndsType EndToEnd --quantMode TranscriptomeSAM \
	--genomeLoad NoSharedMemory --outReadsUnmapped Fastx \
	--outFilterType BySJout --outFileNamePrefix {params.prefix}.

# Index the sorted BAM file for efficient access
samtools index {input.bam}

# Remove PCR duplicates using UMI-tools
umi_tools dedup --method unique -I {input.bam} -S {output.bam} \
	-L {log} --output-stats {output.dedup} 

# Call peaks with MACS
macs3 callpeak -f BAM --nomodel -g hs --keep-dup all \
	--extsize 30 -q 0.05 --cutoff-analysis \
	-t {input.ip.bam} -c {input.input.bam} \
	-n {params.sample} --outdir {params.dir}
```

```shell
# Single-end sequencing
cutadapt -j {threads} --nextseq-trim=20 --action=trim \
	-a AGATCGGAAGAGCACACGTCTGAACTCCAG \
	-o {output.fq} {input.fq}
cutadapt -j {threads} -q 20 -m 20 --action=trim \
	-u 8 -u -4 --rename='{id}_{cut_prefix} {comment}' \
	-o {output.fq} {input.fq}
```
## 3.3 Common Processing

### 3.3.1 Signal Track Generation

#### a). [deepTools](https://deeptools.readthedocs.io/en/develop/)

```shell
# Generate coverage BigWig from BAM
bamCoverage -p {threads} --binSize 10 --extendReads --centerReads \
	--normalizeUsing RPKM -b {input.bam} -o {output.bw}

# Compare two BAM files and generate a log2 ratio BigWig track
bamCompare -p {threads} --binSize 10 --extendReads --centerReads \
	--scaleFactorsMethod None --normalizeUsing RPKM --operation log2 \
	-b1 {ip.bam} -b2 {input.bam} -o {output.bw}
```

### 3.3.2 Quantification

#### a). deepTools

```shell
cat *narrowPeak | sort -k1,1 -k2,2n -k3,3n - | \
	bedtools merge -i - -c 5 -o count,max | \
	awk 'BEGIN {OFS="\t"} { $4="peak" NR; print }' > merged.bed
```

```shell
multiBigwigSummary BED-file -p {threads} --BED {input.bed} -b {input.bam} \
	--labels {sample} -o {output.npz} --outRawCounts {output.tsv}
multiBigwigSummary bins -p {threads} -bs 500 --bwfiles {input.bw} \
	--labels {sample} -o {output.npz} --outRawCounts {output.tsv}
```

#### b). bedtools

```shell
bedtools multicov -bams {input.bam} -bed {targetRegion.bed} > {prefix.peakCounts.txt}	
```

---
# 4. Downstream Analysis

## 4.1 Handling Replicates

## 4.2 Peak Annotation

## 4.3 Motif Discovery

## 4.4 Visualization

### a). [Guitar](https://www.bioconductor.org/packages/release/bioc/html/Guitar.html)

## 4.5 Differential Peaks

> 1. DESeq2 / edgeR
> 2. exomePeak2
> 3. MeTDiff

```R
library(MeTDiff)
metdiff(
    GENE_ANNO_GTF = gtf, EXPERIMENT_NAME = sample_id,
    IP_BAM = control.ip.bam, INPUT_BAM = control.input.bam,
    TREATED_IP_BAM = treat.ip.bam, TREATED_INPUT_BAM = treat.input.bam,
    DIFF_PEAK_CUTOFF_PVALUE = 0.05
)
```

---
# Reference

> 1. Zhao, Jing et al. Genome-wide Identification of Polycomb-Associated RNAs by RIP-seq. Mol Cell. 2010 Dec 22;40(6):939-53. doi: 10.1016/j.molcel.2010.12.011
> 2. High-throughput sequencing of RNA isolated by CLIP (HITS-CLIP): Licatalosi, D., Mele, A., Fak, J. et al. HITS-CLIP yields genome-wide insights into brain alternative RNA processing. Nature 456, 464–469 (2008). https://doi.org/10.1038/nature07488
> 3. Photoactivatable-Ribonucleoside-Enhanced CLIP (PAR-CLIP): Hafner, Markus et al. Transcriptome-wide identification of RNA-binding protein and microRNA target sites by PAR-CLIP. Cell. 2010 Apr 2;141(1):129-41. doi: 10.1016/j.cell.2010.03.009
> 4. Individual-nucleotide resolution CLIP (iCLIP): König, J., Zarnack, K., Rot, G. et al. iCLIP reveals the function of hnRNP particles in splicing at individual nucleotide resolution. Nat Struct Mol Biol 17, 909–915 (2010). https://doi.org/10.1038/nsmb.1838
> 5. Enhanced CLIP (eCLIP): Van Nostrand, E., Pratt, G., Shishkin, A. et al. Robust transcriptome-wide discovery of RNA-binding protein binding sites with enhanced CLIP (eCLIP). Nat Methods 13, 508–514 (2016). https://doi.org/10.1038/nmeth.3810
> 6. Infrared-CLIP (irCLIP): Zarnegar, B., Flynn, R., Shen, Y. et al. irCLIP platform for efficient characterization of protein–RNA interactions. Nat Methods 13, 489–492 (2016). https://doi.org/10.1038/nmeth.3840
> 7. Jinjun Wu et al. ,Dynamics of RNA localization to nuclear speckles are connected to splicing efficiency.Sci. Adv.10,eadp7727(2024).DOI:10.1126/sciadv.adp7727
> 8. Xiao, Y., Chen, YM., Zou, Z. et al. Profiling of RNA-binding protein binding sites by in situ reverse transcription-based sequencing. Nat Methods 21, 247–258 (2024). https://doi.org/10.1038/s41592-023-02146-w
> 9. Masuda A, Kawachi T, Takeda JI, Ohkawara B, Ito M, Ohno K. tRIP-seq reveals repression of premature polyadenylation by co-transcriptional FUS-U1 snRNP assembly. EMBO Rep. 2020 May 6;21(5):e49890. doi: 10.15252/embr.201949890
> 10. Su, R., Fan, LH., Cao, C. et al. Global profiling of RNA-binding protein target sites by LACE-seq. Nat Cell Biol 23, 664–675 (2021). https://doi.org/10.1038/s41556-021-00696-9
> 11. Khyzha, N., Henikoff, S. & Ahmad, K. Profiling RNA at chromatin targets in situ by antibody-targeted tagmentation. Nat Methods 19, 1383–1392 (2022). https://doi.org/10.1038/s41592-022-01618-9
> 12. Cheng, QX., Xie, G., Zhang, X. et al. Co-profiling of in situ RNA-protein interactions and transcriptome in single cells and tissues. Nat Methods 22, 1824–1835 (2025). https://doi.org/10.1038/s41592-025-02774-4.
> 13. Ren J, Luo S, Shi H et al,. Spatial omics advances for in situ RNA biology. Molecular Cell, 2024; 84, 3737-3757. https://doi.org/10.1016/j.molcel.2024.08.002.
> 14. W. Yi, J. Yan, Decoding RNA–Protein Interactions: Methodological Advances and Emerging Challenges. _Advanced Genetics_ 2025, 6, 2500011. https://doi.org/10.1002/ggn2.202500011.
