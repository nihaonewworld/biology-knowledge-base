# Calculate the Fraction of Reads in Peaks (FRiP) score.
# Used by ngs_14_atacseq_pe.
rule frip_score:
    input:
        bam = rules.picard.output.bam,
        peaks = rules.macs.output.peaks
    output:
        os.path.join(OUTPUT_DIR, "05_peaks", "{sample}.frip.txt")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "frip_score.{sample}.txt")
    conda: config["conda_env"]
    shell:
        """
        temp_bed=$(mktemp)
        awk 'BEGIN{{OFS="\\t"}} {{print $1, $2, $3}}' {input.peaks} > $temp_bed

        TOTAL_READS=$(samtools view -c {input.bam})
        READS_IN_PEAKS=$(samtools view -c -L $temp_bed {input.bam})

        FRiP=$(awk -v rip="$READS_IN_PEAKS" -v tot="$TOTAL_READS" \
            'BEGIN {{printf "%.4f", rip/tot}}')

        echo -e "Sample\\tTotalReads\\tReadsInPeaks\\tFRiP" \
            > {output}
        echo -e "{wildcards.sample}\\t$TOTAL_READS\\t$READS_IN_PEAKS\\t$FRiP" \
            >> {output}

        rm $temp_bed
        """
