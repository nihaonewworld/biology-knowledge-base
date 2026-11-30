---
Title: Genome Resequencing
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2022-02-20
Modified: 2023-05-11
Tags:
  - WGS
  - WES
---
# 1. Introduction

> **Whole-genome resequencing** is a high-throughput sequencing approach that identifies **genetic variation** in an individual or organism by sequencing the entire genome and aligning the reads to a reference genome. It detects various types of genomic variation, including single-nucleotide polymorphisms (SNPs), insertions and deletions (InDels), structural variations (SVs), and copy number variations (CNVs). Whole-genome resequencing is widely used in genetic variation analysis, mutation identification, population genetics, evolutionary studies, and disease research.

<figure style="text-align: center; margin: 2rem 0;">
  <img
    src="https://media.springernature.com/full/springer-static/image/art%3A10.1038%2Fs41576-024-00808-9/MediaObjects/41576_2024_808_Fig1_HTML.png"
    alt="Human genetic variation and detection technologies"
    style="max-width: 100%; height: auto;"
    loading="lazy"
  >
  <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
    <strong>Figure 1.</strong> Human genetic variation and detection technologies.
    Source: <a href="https://doi.org/10.1038/s41576-024-00808-9" target="_blank" rel="noopener noreferrer">Collins &amp; Talkowski, 2025</a>.
  </figcaption>
</figure>
<figure style="text-align: center; margin: 2rem 0;">
    <img 
        src="https://gatk.broadinstitute.org/hc/article_attachments/26023438671003" 
        alt="Structural Variation workflow and methodology overview from Broad Institute GATK documentation"
        style="max-width: 100%; height: auto; border-radius: 4px; background: white;"
        loading="lazy"
    >
    <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
        <strong>Figure 2.</strong> Overview of structural variation methodology. 
        Adapted from <a href="https://gatk.broadinstitute.org" target="_blank" rel="noopener noreferrer">Broad Institute GATK Documentation</a>.
    </figcaption>
</figure>

> **DNA substitution mutations** are of two types:
> 1. **Transitions** are interchanges of two-ring purines (A <-> G), or of one-ring pyrimidines (C <-> T): they therefore involve bases of similar shape.
> 2. **Transversions** are interchanges of purine for pyrimidine bases or _v.v._, which therefore involve exchange of one-ring & two-ring structures.
> Although there are _twice_ as many possible transversions, because of the **molecular mechanisms** by which they are generated, transition mutations occur at higher frequency  than transversions. As well, transitions are less likely to result in amino acid substitutions (due to "wobble"), and are therefore more likely to persist as "**_silent substitutions_**" in populations as single nucleotide polymorphisms (SNPs).

<figure style="text-align: center; margin: 2rem 0;">
    <img 
        src="https://www.mun.ca/biology/scarr/Transitions_&_Transversions.gif" 
        alt="Transitions and Transversions mutation animation overview"
        style="max-width: 100%; height: auto; border-radius: 4px; background: white;"
        loading="lazy"
    >
    <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
        <strong>Figure.</strong> Overview of Transitions and Transversions. 
        Adapted from <a href="https://www.mun.ca/biology/scarr/" target="_blank" rel="noopener noreferrer">Memorial University of Newfoundland (MUN) Biology</a>.
    </figcaption>
</figure>


# 2. Experimental Design

## 2.1 Technology

> 1. WGS (Whole Genome Sequencing) sequences most coding and non-coding regions of the genome, enabling broad detection of sequence and structural variants. In a typical short-read sequencing workflow, genomic DNA is fragmented and ligated to adapters to construct sequencing libraries. Depending on the library preparation protocol and DNA input, libraries are prepared with or without PCR amplification before sequencing.
> 2. WES (Whole Exome Sequencing) focuses on protein-coding regions, which constitute approximately 1–2% of the human genome, to identify variants that may affect protein function. It uses hybridization-based target enrichment: fragmented, adapter-ligated DNA molecules hybridize to biotinylated oligonucleotide probes targeting exons, and streptavidin-coated magnetic beads capture the resulting DNA–probe hybrids. After washing away non-target DNA, the enriched fragments are typically PCR-amplified and sequenced.
> 3. SNP arrays genotype predefined variants using allele-specific probes, providing information on genetic variation, copy number, and homozygosity.
> 4. Comparative genomic hybridization (CGH) arrays compare signals from sample and reference DNA to identify genomic copy-number gains and losses.

---
# 3. Data Preprocessing

## 3.1 Quality Control

## 3.2 Trimming Reads

# 4. Upstream Processing

```shell
conda create -n wgs -c bioconda gatk4 ensembl-vep=114
conda install -c bioconda bwa samtools bcftools vcf2maf    
```

## 4.1 Alignment

### a). [BWA](https://github.com/lh3/bwa)

```shell
# Paired-end sequencing
bwa mem -t {threads} -M \
	-R "@RG\tID:{sample}\tSM:{sample}\tLB:WGS\tPL:Illumina" \ 
	{input.index} {input.fq1} {input.fq2} | \
	samtools sort -@ {threads} -o {output.bam}

# Single-end sequencing
bwa mem -t {threads} -M \
	-R "@RG\tID:{sample}\tSM:{sample}\tLB:WGS\tPL:Illumina" \
	{input.index} {input.fq} | \
	samtools sort -@ {threads} -o {output.bam}
```

### b). [Bowtie2](https://github.com/BenLangmead/bowtie2)

```shell
# Paired-end sequencing
bowtie2 -p {threads} -x {params.index} --very-sensitive -I 25 -X 1000 \
	--no-mixed --no-discordant -1 {input.fq1} -2 {input.fq2} | \
	samtools sort -@ {threads} -o {output.bam}

# Single-end sequencing
bowtie2 -p {threads} -x {params.index} --very-sensitive -U {input.fq} | \
	samtools sort -@ {threads} -o {output.bam}
```

### c). [Bowtie](https://github.com/BenLangmead/bowtie)

```shell
# Paired-end sequencing
bowtie -p {threads} -x {input.index} -S -I 25 -X 1000 \
	-1 {input.fq1} -2 {input.fq2} | \
	samtools sort -@ {threads} -o {output.bam}

# Single-end sequencing
bowtie -p {threads} -x {input.index} -S -U {input.fq} | \
	samtools sort -@ {threads} -o {output.bam}
```

## 4.2 Filtering of Reads

```shell
# Pipeline 1
samtools index {input.bam} {output.bai}
samtools stats {input.bam} > {output.stats}
samtools idxstats {input.bam} > {output.idxstats}

samtools view -q 30 -f 2 -F 1804 -u -e 'rname != "chrM"' {input.bam} | \
	samtools sort -@ {threads} -o {output.bam}

picard -Xmx4G AddOrReplaceReadGroups -I {input.bam} -O {output.rg_bam} \
	--RGID 1 --RGLB {params.lib_id} --RGSM {params.lib_id} \
	--RGPL ILLUMINA --RGPU unit --TMP_DIR {resources.tmpdir}

picard -Xmx4G MarkDuplicates \
	--VALIDATION_STRINGENCY LENIENT --ASSUME_SORT_ORDER coordinate \
	--REMOVE_DUPLICATES true --TMP_DIR {resources.tmpdir} \
	-I {input.rg_bam} -M {output.rmdup} -O {output.bam}

samtools index {input.bam} {output.bai}
```

```shell
# Pipeline 2
picard -Xmx4G EstimateLibraryComplexity -I {input.bam} \
	-O {output.complexity.txt}

samtools collate -@ 1 -u -O {input.bam} | \
	samtools fixmate -@ 1 -m -u - - | \
	samtools sort -@ 2 -u - | \
	samtools markdup -@ 2 -r -f {output.rmdup.txt} - - | \
	samtools view -@ 1 -h -u -q 30 -f 2 -F 1804 -e 'rname != "chrM"' - | \
	samtools sort -@ 2 -o {output.bam}

samtools index {input.bam} {output.bai}
samtools stats {input.bam} > {output.stats.txt}
samtools idxstats {input.bam} > {output.idxstats}
```

### 4.2.1 PCR Duplicates Reads

#### a). [Picard](https://broadinstitute.github.io/picard/index.html)

> When the input is coordinate-sorted, unmapped mates of mapped records and supplementary/secondary alignments are not marked as duplicates. However, when the input is query-sorted (actually query-grouped), then unmapped mates and secondary/supplementary reads are not excluded from the duplication test and can be marked as duplicate reads. Spark is used for parallelism in GATK 4 and can speed up the process relative to the serial tools.

```shell
# Sort by coordinates (required)
samtools sort -@ {threads} {input.bam} -o {output.sorted.bam}
# Remove PCR duplicates
picard MarkDuplicates --REMOVE_DUPLICATES true \
    --VALIDATION_STRINGENCY LENIENT -I {input.sorted.bam} \
    -M {output.rmdupstat} -O {output.rmdup.bam}
# Mark PCR duplicates
picard MarkDuplicates --REMOVE_DUPLICATES false \
    --VALIDATION_STRINGENCY LENIENT -I {input.sorted.bam} \
    -M {output.rmdupstat} -O {output.marked.bam}
```

```shell
gatk --java-options "-Xmx20G -Djava.io.tmpdir=./" MarkDuplicates --INPUT <.bam> \
    --OUTPUT ${sample}.marked.bam -M ${sample}.metrics
# Fix Mate Information
gatk --java-options "-Xmx20G -Djava.io.tmpdir=./" FixMateInformation -SO coordinate \
    -I ${sample}.marked.bam -O ${sample}.marked.fixed.bam
samtools index ${sample}.marked.fixed.bam
```

```shell
source activate wes
GATK=/home/jmzeng/biosoft/gatk4/gatk-4.0.6.0/gatk
ref=/public/biosoft/GATK/resources/bundle/hg38/Homo_sapiens_assembly38.fasta
snp=/public/biosoft/GATK/resources/bundle/hg38/dbsnp_146.hg38.vcf.gz
indel=/public/biosoft/GATK/resources/bundle/hg38/Mills_and_1000G_gold_standard.indels.hg38.vcf.gz  

for sample in {7E5239.L1,7E5240,7E5241.L1}
do 
echo $sample  
# Elapsed time: 7.91 minutes
gatk MarkDuplicates \
    -I $sample.bam \
    -O ${sample}_marked.bam \
    -M $sample.metrics \
    1>${sample}_log.mark 2>&1 


## Elapsed time: 13.61 minutes
gatk FixMateInformation \
    -I ${sample}_marked.bam \
    -O ${sample}_marked_fixed.bam \
    -SO coordinate \
    1>${sample}_log.fix 2>&1 

samtools index ${sample}_marked_fixed.bam

```

## 4.3 GATK Preprocessing

```shell
conda install bioconda::gatk4

# 1000 Genomes Project
KNOWN_INDELS="Mills_and_1000G_gold_standard.indels.hg38.vcf.gz"
# NCBI dbSNP database
DBSNP="Homo_sapiens_assembly38.dbsnp138.vcf.gz"
```

### 4.3.1 Indel Realignment

> Standalone Indel Realignment is obsolete in GATK4. Contemporary tools like `HaplotypeCaller` natively perform local de novo assembly, resolving Indel-associated alignment artifacts directly during variant calling.

```shell
# Identify intervals where indels cause misalignment
java -jar GenomeAnalysisTK.jar -T RealignerTargetCreator \
	-R {input.ref.fa} -I {input.bam} -known {KNOWN_INDELS} \
	-o {output.target_intervals.list}
# Realign the reads around the identified intervals
java -jar GenomeAnalysisTK.jar -T IndelRealigner \
	-R {input.ref.fa} -I {input.bam} \
	-targetIntervals {input.target_intervals.list} \
	-o {output.realigned_reads.bam}
```

### 4.3.2 Base Recalibrator

> BaseRecalibrator: Generates recalibration table for Base Quality Score Recalibration (BQSR)
> ApplyBQSR: Apply base quality score recalibration
> AnalyzeCovariates: Evaluate and compare base quality score recalibration (BQSR) tables

```shell
# Build the recalibration model table
gatk BaseRecalibrator \
	--known-sites {DBSNP} --known-sites {KNOWN_INDELS} \
	-R {input.ref.fa} -I {input.realigned_reads.bam} \
	-O {output.recalibration.table}

# Apply the recalibration to adjust base quality scores in the BAM file
gatk ApplyBQSR -bqsr {ipput.recalibration.table} \
	-R {input.ref.fa} -I {input.realigned_reads.bam} \
	-O {output.recalibrated_reads.bam}
#
gatk AnalyzeCovariates -bqsr {ipput.recalibration.table} \
    -plots {output.AnalyzeCovariates.pdf}
```

## 4.4 Somatic

### 4.4.1 SNV, MNV & InDel

#### MuTect2

```shell
# Call candidate somatic SNVs and small indels
gatk Mutect2 \
	-R {input.ref.fa} \
	--germline-resource {af-only-gnomad.hg38.vcf.gz} \
	-I {input.tumor.recalibrated_reads.bam} \
	-I {input.normal.recalibrated_reads.bam} \
	-tumor {params.tumor_name} \
	-normal {params.normal_name} \
	--disable-read-filter MateOnSameContigOrNoMappedMateReadFilter \
	--max-mnp-distance 0 \
	--af-of-alleles-not-in-resource 0.0000025 \
	--panel-of-normals {PON} \
	--f1r2-tar-gz {output.f1r2.tar.gz} \
	--bam-output {output.bam}
	-O {output.unfiltered.vcf.gz}

# ?
gatk GenomicsDBImport \
	-R {input.ref.fa} -L {input.interval_list} \
	--merge-input-intervals TRUE $(ls *.vcf.gz | awk '{print "-V "$0" "}') \
	--genomicsdb-workspace-path pon_db

# Learn the read orientation artifact model
gatk LearnReadOrientationModel \
    -I {input.f1r2.tar.gz} \
    -O {output.read_orientation_model.tar.gz}

# Summarize allele counts at common SNP sites in the tumor sample
gatk GetPileupSummaries \
    -I {input.tumor.recalibrated_reads.bam} \
    -V {COMMON_BIALLELIC_SITES} \
    -L {COMMON_BIALLELIC_SITES} \
    -O {output.tumor.pileups.table}

# Summarize allele counts at common SNP sites in the matched normal sample
gatk GetPileupSummaries \
    -I {input.normal.recalibrated_reads.bam} \
    -V {COMMON_BIALLELIC_SITES} \
    -L {COMMON_BIALLELIC_SITES} \
    -O {output.normal.pileups.table}

# Estimate cross-sample contamination and tumor segmentation
gatk CalculateContamination \
    -I {input.tumor.pileups.table} \
    --matched-normal {input.normal.pileups.table} \
    --tumor-segmentation {output.tumor.segments.table} \
    -O {output.contamination.table}

# Filter candidate variants using contamination and artifact models
gatk FilterMutectCalls \
    -R {input.ref.fa} \
    -V {input.unfiltered.vcf.gz} \
    --stats {input.unfiltered.vcf.gz.stats} \
    --contamination-table {input.contamination.table} \
    --tumor-segmentation {input.tumor.segments.table} \
    --ob-priors {input.read_orientation_model.tar.gz} \
    -O {output.filtered.vcf.gz}

# Retain only variants that pass all filters
gatk SelectVariants \
    -R {input.ref.fa} \
    -V {input.filtered.vcf.gz} \
    --exclude-filtered true \
    -O {output.somatic.pass.vcf.gz}
```

### 4.4.2 Structural Variation

#### [BRASS](https://github.com/cancerit/BRASS)

> BRASS analyses one or more related BAM files of paired-end sequencing to determine potential rearrangement breakpoints.

### 4.4.3 CNV

Copy Number Variation (CNV) refers to a type of structural genomic variation in which segments of DNA, typically ranging from kilobases to several megabases in length, are duplicated or deleted, resulting in variation in the number of copies of specific genomic regions among individuals. CNVs can influence gene dosage, disrupt gene structure, or alter gene regulation, thereby contributing to phenotypic diversity, disease susceptibility, and evolutionary processes.

#### a). [CNVkit](https://github.com/etal/cnvkit)

> CNVkit is a Python library and command-line software toolkit to infer and visualize copy number from **hybrid capture** high-throughput DNA sequencing data.
> - Python 3.10
> - Talevich E, Shain AH, Botton T, Bastian BC (2016) CNVkit: Genome-Wide Copy Number Detection and Visualization from Targeted DNA Sequencing. PLOS Computational Biology 12(4): e1004873. https://doi.org/10.1371/journal.pcbi.1004873

```shell
# python v3.10 (recommanded)
pip install cnvkit
# conda
conda create -n cnvkit -y -c bioconda cnvkit
```

```shell
# Calculate the sequence-accessible coordinates in chromosome
cnvkit.py access {input.genome.fa} -o {output.access.bed}
# 
conda install -c bioconda ucsc-gtftogenepred
gtfToGenePred -genePredExt -allErrors -ignoreGroupsWithoutExons -geneNameAsName2 {input.gtf} /dev/stdout | \
    awk 'BEGIN {FS="\t"; OFS="\t"} {print $12, $1, $2, $3, $4, $5, $6, $7, $8, $9, $10}' \
    > {output.refFlat}

skg_convert.py mm39_refFlat.txt -t bed -o refFlat.bed
```

```shell
# Prepare a BED file of baited regions for use with CNVkit
cnvkit.py target {input.baits.bed} --annotate {input.refFlat.txt} \
    --split -o {output.target.bed}
# Derive a BED file off-target/”antitarget” regions.
cnvkit.py antitarget {input.target.bed} -g {input.access.bed} \
    -o {output.antitargets.bed}
# Quickly estimate read counts or depths in a BAM file
cnvkit.py autobin {input.bam} --method hybrid \
    -t {input.target.bed} -g {input.access.bed}
```

```shell
# Hybrid capture (targeted regions), WES
cnvkit.py batch {input.tumor.bam} --normal {input.normal.bam} \
    --fasta {input.genome.fa} --access {input.access.bed} \
    --targets {input.target.bed} --annotate {input.refFlat.txt} \
    --processe {threads} --output-reference {output.reference.cnn} \
    --scatter --diagram --output-dir {output.dir}
# --method hybrid
```

```shell
# WGBS
cnvkit.py batch {input.tumor.bam} -n {input.normal.bam} \
    -m wgs -f {input.genome.fa} -g {input.access.bed} \
    --annotate {input.refFlat.bed} \
    -p {threads} --output-reference {output.reference.cnn} \
    --scatter --diagram -d {output.dir}
```

#### [AscatNGS](https://github.com/cancerit/ascatNgs)

> AscatNGS contains the Cancer Genome Projects workflow implementation of the ASCAT copy number algorithm for paired end sequencing.

### 4.4.4 CIN

#### [CINSignatureQuantification](https://github.com/markowetzlab/CINSignatureQuantification)

> CINSignatureQuantification is a R package to quantify signatures of chromosomal instability on absolute copy number.

### 4.4.5 MSI
#### a). [MSIsensor2](https://github.com/niu-lab/msisensor2)

> MSIsensor2 is a novel algorithm based machine learning, featuring a large upgrade in the microsatellite instability (MSI) detection for tumor only sequencing data, including Cell-Free DNA (cfDNA), Formalin-Fixed Paraffin-Embedded(FFPE) and other sample types.

```shell
msisensor2 msi -b {threads} -M {input.models} -t {input.bam} -o {output.prefix}
```

#### b). [MSIsensor-pro](https://github.com/xjtu-omics/msisensor-pro)

> MSIsensor-pro is an updated version of msisensor. MSIsensor-pro evaluates Microsatellite Instability (MSI) for cancer patients with next generation sequencing data. It accepts the whole genome sequencing, whole exome sequencing and target region (panel) sequencing data as input.

### 4.4.6 Tumor Purity

```shell
# af-only-gnomad.hg38.SNP_biallelic.vcf.gz
gatk SelectVariants -R <Homo_sapiens_assembly38.fasta> -V <af-only-gnomad/af-only-gnomad.hg38.vcf.gz> \
    --select-type-to-include SNP --restrict-alleles-to BIALLELIC -O af-only-gnomad.hg38.SNP_biallelic.vcf.gz
# GetPileupSummaries
germine_biallelic_vcf=/home/gongyuqi/ref/GATK/hg38/af-only-gnomad/af-only-gnomad.hg38.SNP_biallelic.vcf.gz
genomic_intervals=/home/gongyuqi/ref/GATK/hg38/v0/wgs_calling_regions.hg38.interval_list
gatk GetPileupSummaries -L <wgs_calling_regions.hg38.interval_list> -V <af-only-gnomad.hg38.SNP_biallelic.vcf.gz> \
    -I SRR12135911_bqsr.bam -O SRR12135911.pileups.table
gatk GetPileupSummaries -L <wgs_calling_regions.hg38.interval_list> -V <af-only-gnomad.hg38.SNP_biallelic.vcf.gz> \
    -I SRR12135912_bqsr.bam -O SRR12135912.pileups.table
# CalculateContamination
gatk CalculateContamination -I SRR12135912.pileups.table -matched SRR12135911.pileups.table \
    -O HQ461-untreated.calculatecontamination.table
# FilterMutectCalls
nohup gatk FilterMutectCalls  -R <Homo_sapiens_assembly38.fasta> -V HQ461-untreated.Mutect2.vcf \
    --contamination-table HQ461-untreated.calculatecontamination.table -O HQ461-untreated.filtered.Mutect2.vcf
```

#### a). [Sequenza](https://sequenzatools.bitbucket.io)

> `Sequenza` is a tool to analyze genomic sequencing data from paired normal-tumor samples, including cellularity and ploidy estimation; mutation and copy number (allele-specific and total copy number) detection, quantification and visualization
> `Sequenza-utils`: Parse information from tumor and normal sequencing data (SAM/BAM, mpileup, VCF) to produce a file format suitable for the sequenza R package.

```shell
sequenza-utils bam2seqz -n {params.normal_name} -t {params.toumr_name} \
	-S {params.samtools.path} --fasta {input.ref.fa} \
	-gc {hg19.gc50Base.wig.gz} -o {output.seqz.gz}
sequenza-utils seqz_binning -w 50 --seqz {input.seqz.gz} \
	-o out {output.small.seqz.gz}
```

```r
install.packages("sequenza")
library(sequenza)

# sequenza.extract: process seqz data, normalization and segmentation
test <- sequenza.extract(data.file, verbose = FALSE)
# sequenza.fit: run grid-search approach to estimate cellularity and ploidy
CP <- sequenza.fit(test)
# sequenza.results: write files and plots using suggested or selected solution
sequenza.results(
	sequenza.extract = test, cp.table = CP, 
	sample.id = "Test", out.dir = "TEST")

# plot
cp.plot(CP)
cp.plot.contours(
	CP, add = TRUE, likThresh = c(0.999, 0.95), 
	col = c("lightsalmon", "red"), pch = 20)

chromosome.view(
	mut.tab = test$mutations[[1]], baf.windows = test$BAF[[1]],
	ratio.windows = test$ratio[[1]],  min.N.ratio = 1,
	segments = test$segments[[1]],
	main = test$chromosomes[1],
	cellularity = 0.89, ploidy = 1.9, 
	avg.depth.ratio = 1)
```

#### b). [TPES](https://bitbucket.org/l0ka/tpes/src/master/)

> TPES (Tumor purity estimation from SNVs) is a bioinformatics R package for the estimation of the tumor purity from single-nucleotide variants (SNVs).

```r
library(TPES)
head(TCGA_A8_A0A7_seg)
head(TCGA_A8_A0A7_maf)
head(TCGA_A8_A0A7_ploidy)

TPES_purity(ID= "TCGA-A8-A0A7", SEGfile = TCGA_A8_A0A7_seg,
            SNVsReadCountsFile =TCGA_A8_A0A7_maf, ploidy = TCGA_A8_A0A7_ploidy,
            RMB = 0.47, maxAF= 0.55, minCov = 10, minAltReads = 5, minSNVs = 10)

TPES_report(ID= "TCGA-A8-A0A7", SEGfile = TCGA_A8_A0A7_seg,
            SNVsReadCountsFile =TCGA_A8_A0A7_maf, ploidy = TCGA_A8_A0A7_ploidy,
            RMB = 0.47, maxAF = 0.55, minCov =10, minAltReads = 5, minSNVs = 10)
```

## 4.5 Germline

### 4.5.1 SNV & InDel
#### HaplotypeCaller

> The HaplotypeCaller is capable of calling SNPs and indels simultaneously via local de-novo assembly of haplotypes in an active region.
> GenomicsDBImport merge GVCFs from multiple samples
> GenotypeGVCFs: This tool is designed to perform joint genotyping on a single input, which may contain one or many samples.
> GatherVcfs: Gathers multiple VCF files from a scatter operation into a single VCF file.

```shell
gatk HaplotypeCaller -ERC GVCF --dbsnp {DBSNP} -R {input.ref.fa} \
	-I {input.bam} -O {output.vcf}

gatk GenomicsDBImport --max-num-intervals-to-import-in-parallel 3 \
	-R {input.ref.fa} --intervals chr1 \
	-V {input_1.vcf.gz} -V {input_2.vcf.gz} \
	--genomicsdb-workspace-path {output.chr1_gdb}

gatk GenotypeGVCFs -R {reference.fa} -V {input.chr1_gdb} -O {output.chr1.vcf.gz}

picard GatherVcfs  I=chr1.vcf.gz I=chr2.vcf.gz ... O=merged.vcf.gz
```

## 4.6 Filter

### [BCFtools](https://github.com/samtools/bcftools)

```shell
conda install -c bioconda bcftools

bcftools stats -F {input.ref.fa} {input.vcf} >{output.stats.txt}
```

## 4.7 Annotation

### a). [Ensembl VEP](https://github.com/ensembl/ensembl-vep) - [vcf2maf](https://github.com/mskcc/vcf2maf)

> The **Ensembl Variant Effect Predictor (Ensembl VEP)** predicts the molecular consequence of your variants, ( SNVs, short variants and structural variants ) on genes, transcripts, protein sequences and regulatory regions.
> - **VEP** (Variant Effect Predictor) predicts the functional effects of genomic variants.
> - **Haplosaurus** uses phased genotype data to predict whole-transcript haplotype sequences.
> - **Variant Recoder** translates between different variant encodings.
> 
> `vcf2maf`: To convert a [VCF](https://samtools.github.io/hts-specs//) into a [MAF](https://docs.gdc.cancer.gov/Data/File_Formats/MAF_Format), each variant must be mapped to only one of all possible gene transcripts/isoforms that it might affect.
> [`mafsmith`](https://github.com/nf-osi/mafsmith): A complete, fast rewrite of [vcf2maf](https://github.com/mskcc/vcf2maf) in Rust, designed as a drop-in replacement.

```shell
conda install -c bioconda ensembl-vep=114

# VEP cache
wget https://ftp.ensembl.org/pub/release-114/variation/indexed_vep_cache/homo_sapiens_vep_114_GRCh38.tar.gz
```

```shell
conda install -c bioconda vcf2maf

perl vcf2maf.pl --ref-fasta {input.ref.fa} \
	--tumor-id {params.tumor.name} \
	--normal-id {params.normal.name} \
	--species homo_sapiens \
	--ncbi-build GRCh38 \
	--cache-version 114 \
	--vep-path {params.vep.path} \
	--vep-data {params.vep.cache} \
	--vep-forks {threads} \
	--retain-info TVAF,TDP,NVAF,NDP,TAL \
	--tmp-dir {params.temp.path} \
	--input-vcf {input.vcf} \
	--output-maf {output.maf}
```

> 1. `TVAF`: Tumor Variant Allele Frequency
> 2. `TDP`: Tumor Depth
> 3. `NVAF`: Normal Variant Allele Frequency
> 4. `NDP`: Normal Depth
> 5. `TAL`: Tumor Allele Length

### b). [SnpEff & SnpSift](https://github.com/pcingola/SnpEff)

> Genomic variant annotations, and functional effect prediction toolbox.

```shell
java -jar snpEff.jar databases | less
java -jar snpEff.jar databases | grep -i GRCh38
# Download pre-built database
java -jar snpEff.jar download GRCh38.99
```

```shell
# Variant Annotation with SnpEff
java -jar snpEff.jar -v -stats {output.html} \
	{params.database} {input.vcf} >{output.anno.vcf}

# Counting variants in case and control subjects.
java -jar SnpSift.jar caseControl -v -tfam {input.tfam} \
	{input.anno.vcf} >{output.anno.cc.vcf}

# Filtering variants
java -jar SnpSift.jar \
	filter "( na FILTER ) | (FILTER = 'PASS')" \
	{input.anno.vcf} > {output.filtered.vcf}
java -jar SnpSift.jar \
	filter "(ANN[0].IMPACT has 'HIGH') | (ANN[0].IMPACT has 'MODERATE')" \
	{input.filtered.vcf} > {output.filtered2.vcf}
```

### Others

> [VAGrENT](https://github.com/cancerit/VAGrENT)is a suite of perl modules that compares genomic variations with reference genome annotations and generates the possible effects each variant may have on the transcripts it overlaps. It evaluates each variation/transcript combination and describes the effects in the mRNA, CDS and protein sequence contexts. It provides details of the sequence and position of the change within the transcript/protein as well as Sequence Ontology terms to classify its consequences.

# 5. Downstream Analysis

## 5.1 Significantly Mutated Genes

### [dNdScv](https://github.com/im3sanger/dndscv)

> The `dNdScv` R package is a group of maximum-likelihood dN/dS methods designed to quantify selection in cancer and somatic evolution

## 5.1 GWAS

> Genome-wide association study (GWAS)

## 5.2 Gene Family Analysis

> 1. Download HMM model by protein motif id from **Pfam** database
> 2. Search protein with motif by **hmmsearch**
> 3. Construct evolutionary tree by MEGA-X
> 4. Search motif by MEME to reveal gene function
> 5. Draw gene chromosome location map
> 6. Gene structure analysis
> 7. Ka/Ks calculator

```shell
hmmsearch --cut_tc --domtblout NB-ARC-PF00931.txt NB-ARC-PF00931.hmm Arabidopsis_thaliana.TAIR10.pep.all.fa
```

## 5.3 eccDNA

---
# Database

> 1. [dbSNP](https://www.ncbi.nlm.nih.gov/snp/) contains human single nucleotide variations, microsatellites, and small-scale insertions and deletions along with publication, population frequency, molecular consequence, and genomic and RefSeq mapping information for both common variations and clinical mutations.
> 2. [ClinVar](https://www.ncbi.nlm.nih.gov/clinvar/) aggregates information about genomic variation and its relationship to human health.
> 3. [OMIM](https://omim.org/): An Online Catalog of Human Genes and Genetic Disorders.
> 4. [gnomAD](https://gnomad.broadinstitute.org/): The Genome Aggregation Database is a resource developed by an international coalition of investigators, with the goal of aggregating and harmonizing both exome and genome sequencing data from a wide variety of large-scale sequencing projects, and making summary data available for the wider scientific community.

---
# Reference

> 1. [GATK, Genome Analysis Toolkit](https://gatk.broadinstitute.org/hc/en-us)
> 2. [A practical introduction to GATK 4 on Biowulf](https://hpc.nih.gov/training/gatk_tutorial/)
> 3. Nunes, L., Li, F., Wu, M. _et al._ Prognostic genome and transcriptome signatures in colorectal cancers. _Nature_ **633**, 137–146 (2024). https://doi.org/10.1038/s41586-024-07769-3.