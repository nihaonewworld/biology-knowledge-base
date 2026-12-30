---
Title: High Confidence Peak Sets
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2026-08-31
Modified: 2026-11-28
Tags:
  - ChIP-seq
  - CUTTag
  - ATAC-seq
  - RIP-seq
---
# 1. High Confidence Peak Sets

Current scripts: [BEDTools workflow](../05_Pipelines/scripts/reproducible_peaks.sh), [IDR workflow](../05_Pipelines/scripts/reproducible_peaks_idr.sh), and [alternative Python implementation](../05_Pipelines/scripts/reproducible_peaks.py).

## 1.1 Overlapping Peaks

### a). [BEDTools](https://github.com/arq5x/bedtools2)

```shell
# Overlapping Peaks (Two replicates)
bedtools intersect -a {input.peaks1.bed} {input.peaks2.bed} \
	-f 0.50 -r -wa -wb >{output.overlaps.txt}
bedtools intersect -a {input.peaks1.bed} {input.peaks2.bed} \
	-f 0.50 -r -wo >{output.overlaps.txt}

# BED6
bedtools intersect -a {input.peaks1.bed6} {input.peaks2.bed6} \
	-f 0.50 -r -wo | awk \
	'{print $1, ($2 > $8 ? $2 : $8), ($3 < $9 ? $3 : $9), $4, $5, $6}' OFS="\t" \
	>{output.overlaps.bed6}

# narrowPeak
bedtools intersect -a {input.peaks1.narrowPeak} {input.peaks2.narrowPeak} \
	-f 0.50 -r -wo | awk \
	'{print $1, ($2 > $12 ? $2 : $12), ($3 < $13 ? $3 : $13), $4, $5, "$6"}' OFS="\t" \
	>{output.overlaps.bed6}

# -s: strandedness
```

```shell
# Overlapping Peaks (Three or more replicates)
LC_ALL=C sort -k1,1 -k2,2n {input.bed} | \
	bedtools merge -i - > {output.sorted.bed3}
bedtools sort -i {input.bed} | \
	bedtools merge -i - > {output.sorted.bed3}

# Identifies common intervals among multiple
bedtools multiinter \
	-i {input.peaks1.bed} {input.peaks2.bed} ... {input.peaksN.bed}
	> {output.segment_support.tsv}

# k-of-n coverage
awk '$4 >= 2' {input.segment_support.tsv} | \
	bedtools merge -i - > {output.bed}
```

### b). [GenomicRanges](https://bioconductor.org/packages/release/bioc/html/GenomicRanges.html)

```R
overlap_idx <- overlapsAny(
	peaks_rep1, peaks_rep2, minoverlap = 1L, ignore.strand = TRUE
)

# Find peaks in rep1 that overlap with rep2
common_peaks_rep1 <- peaks_rep1[overlap_idx]
common_peaks_rep1 <- peaks_rep1[peaks_rep1 %over% peaks_rep2]
# Find peaks in rep1 that do not overlap with rep2
unique_peaks_rep1 <- peaks_rep1[!peaks_rep1 %over% peaks_rep2]
```

```R
# Merge all peaks into a non-redundant candidate set
candidate_peaks <- unlist(peaks_list, use.names = FALSE) |> 
	reduce()
# Retain candidate peaks present in both replicates
consensus_peaks <- candidate_peaks[
	candidate_peaks %over% peaks_rep1 & 
	candidate_peaks %over% peaks_rep2
]
```

```R
# Generate an overlap matrix across all samples
overlap_mat <- vapply(
	peaks_list, function(p) candidate_peaks %over% p, 
	logical(length(candidate_peaks))
)

# Calculate sample support count
candidate_peaks$n_supported <- rowSums(overlap_mat)

# Filter for consensus peaks supported by at least 2 samples
consensus_peaks <- candidate_peaks[candidate_peaks$n_supported >= 2, ]
```

## 1.2 Pooled Peaks

> Reads from biological replicates within each condition are pooled before peak calling to increase sequencing depth and improve sensitivity to weak signals. Peaks supported by independently called peaks in a prespecified number of replicates are retained as reproducible peaks. For differential analysis, fragments are counted separately in each replicate across a common set of regions to account for biological variability.
> 
> 1. HOMER
> 2. Genrich

```shell
bedtools coverage -a {input.pooled.bed3} -b {input.peaks.narrowPeak} | \
	cut -f 7 >{output.coverage_fraction.txt}

paste {input.pooled.bed3} {input.peaks1.coverage_fraction.txt} ... | \
	awk 'BEGIN {OFS="\t"} 
		{
			support = ($4 >= 0.5) + ($5 >= 0.5) + ($6 >= 0.5) 
			if (support >= 2) print $0,support 
		}' > {output.pooled_supported.tsv}

cut -f 1-3 {input.pooled_supported.tsv} > {output.pooled_supported.bed3}
```

## 1.3 Fixed-width Summits

> After initial peak calling with MACS2, a multi-step filtering process was used to create a high-confidence consensus peak set. Briefly, peak summits were extended to 500 bp fixed-width windows and filtered against ENCODE blacklisted regions. To account for differences in sequencing depth and signal-to-noise ratios, MACS2 scores ($-log_{10}(p	ext{-value})$) were converted to "Score Per Million" (SPM) by dividing each peak score by the total sum of peak scores within the sample and scaling by $10^6$. High-confidence peaks were defined as those with an $SPM 	extgreater= 3$ that were consistently observed in at least two biological replicates with a minimum of 50% reciprocal overlap.
> 
> - M. Ryan Corces et al. ,The chromatin accessibility landscape of primary human cancers.Science362,eaav1898(2018). DOI:10.1126/science.aav1898.
> - https://github.com/corceslab/ATAC_IterativeOverlapPeakMerging

```shell
# Extract summits, slop to 500bp, filter blacklists, and resolve intra-sample redundancy
awk 'BEGIN{OFS="\t"} $1 ~ /^chr([1-9]|[1-2][0-9]|X|Y)$/ { 
		summit = $2 + $10
		print $1, summit, summit+1, $4, $8, $6 
	}' {input.narrowPeak} | \
	bedtools slop -b 250 -g {input.chrom.sizes} | \
	bedtools intersect -v -a - -b {input.blacklist.bed} | \
	sort -k1,1 -k2,2n | \
	bedtools cluster -i - | \
	sort -k7,7n -k5,5nr | \
	awk 'BEGIN{OFS="\t"} !seen[$7]++ {print $1,$2,$3,$4,$5,$6}' \
	> {output.bed}

# Calculate the sum of all peak scores for normalization
SUM_SCORE=$(awk '{s += $5} END {print s}' {input.bed})
awk -v sum="$SUM_SCORE" 'BEGIN{OFS="\t"} {
	spm = $5 * 1e6 / sum
	if (spm >= 3) {
		$5 = spm
		print $0
	}
}' output.bed > output.spm.bed

# Filter peaks present in at least 2 replicates (min 50% reciprocal overlap)
bedtools intersect -a {input.rep1.bed} \
	-b {input.rep2.bed} {input.rep3.bed} \
	-f 0.5 -r -u > {output.rep1.validated.bed}
bedtools intersect -a {input.rep2.bed} \
	-b {input.rep1.bed} {input.rep3.bed} \
	-f 0.5 -r -u > {output.rep2.validated.bed}
bedtools intersect -a {input.rep1.bed} \
	-b {input.rep1.bed} {input.rep2.bed} \
	-f 0.5 -r -u > {output.rep3.validated.bed}

# Combine all validated peaks and select the one with the highest SPM for overlapping regions
cat {input.validated.bed} | \
	sort -k1,1 -k2,2n | \
	bedtools cluster -i - | \
	sort -k7,7n -k5,5nr | \
	awk 'BEGIN{OFS="\t"} !seen[$7]++ {print $1,$2,$3,$4,$5,$6}' \
	> {output.high_confidence_consensus_peaks.bed}
```

```shell
# Script
~/biology-knowledge-base/05_Pipelines/scripts/legacy_reproducible_peaks/get_high_confidence_consensus_peaks.sh \
	-g {input.chrom.sizes} -b {input.blacklist.bed} \
	-o {output.prefix} {input.narrowPeak}
```

## 1.4 [IDR](https://github.com/nboley/idr) (ENCODE)

> The IDR (Irreproducible Discovery Rate) framework is a uniﬁed approach to measure the reproducibility of ﬁndings identiﬁed from replicate experiments and provide highly stable thresholds based on reproducibility. 
> Limitation: **Only two replicate** experiments can be performed. **Pairwise IDR** for 3 replicates.
> 
> - Harvard Chan Bioinformatics Core (HBC): [Handling replicates with IDR](https://hbctraining.github.io/Intro-to-ChIPseq/lessons/07_handling-replicates-idr.html)
> - `idr`: Python (Github) or R package (CRAN)

```shell
# Sort peak by -log10(p-value)
sort -k8,8nr {input.narrowPeak} > {output.sorted.narrowPeak}

# Peak consistency between true replicates (narrowPeak, broadPeak, bed)
idr --samples {input.peak1.narrowPeak} {input.peak2.narrowPeak} \
	--input-file-type narrowPeak --rank p.value \
	--plot -l {log} -o {output.idr.txt}

idr --samples {input.peak1.narrowPeak} {input.peak2.narrowPeak} \
	--peak-list {input.pooled.narrowPeak} \
	--input-file-type narrowPeak --rank p.value \
	--idr-threshold 0.05 \
	--plot -l {log} -o {output.idr.txt}

```

## 1.5 [MSPC](https://github.com/Genometric/MSPC/) & [rMSPC](https://www.bioconductor.org/packages/release/bioc/html/rmspc.html)

> MSPC: uses combined evidence from replicated experiments to evaluate peak calling output, rescuing peaks, and reduce false positives. It takes any number of replicates as input and improves sensitivity and specificity of peak calling on each, and identifies consensus regions between the input samples. MSPC comparatively evaluates ChIP-seq peaks and combines the statistical significance of repeated evidences, with the aim of lowering the minimum significance required to “rescue” weak peaks; hence reducing false-negatives.
> The rmspc package runs MSPC (Multiple Sample Peak Calling) software using R.

```shell
mspc -i {input.peak1.bed} {input.peak2.bed} {input.peak3.bed} \
	-r bio -w 0.05 -s 0.01 -c 2 -d {threads} -o {output.bed}
# -p {input.parser_config_for_MSPC.json}: Parser Configuration
```

## 1.6 [ChIP-R](https://github.com/rhysnewell/ChIP-R)

> ChIP-R uses an adaptation of the rank product statistic to assess the reproducibility of ChIP-seq peaks by incorporating information from multiple ChIP-seq replicates and "fragmenting" peak locations to better combine the information present across the replicates.

```shell
conda install bioconda::chip-r

# Require at least two contributing replicates out of three.
chipr -m 2 --rankmethod pvalue --alpha 0.05 \
	-i {input.peak1.narrowPeak} {input.peak2.narrowPeak} {input.peak3.narrowPeak} \
	-o {output.bed}
```

# 2. Unified Count Set for Differential Analysis

## 2.1 Union Peaks

```shell
# Union peaks
cat {input.peaks.bed} | \
	sort -k1,1 -k2,2n - | \
	bedtools merge -d 0 -c 5 -o max -i - | \
	awk 'BEGIN{OFS="\t"} {print $1, $2, $3, "peak"NR, $4, "."}' > {output.bed}
```

---
# Reference

