# Splitting bam based on strand specificity
# Used by ngs_22_ripseq_pe.
rule samtools_split:
    input:
        os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}.bam")
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}"), 
            plus_bam = "_plus.bam", minus_bam = "_minus.bam")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "samtools_split.{lib_id}.txt")
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        echo "Using XS-tag based splitting method..."
        samtools view -@ 1 -h {input} | \
            tee >(awk '/^@/ || /XS:A:\\+/' | \
            samtools view -@ 1 -bS - | \
            samtools sort -@ 2 -o {output.plus_bam}) | \
            awk '/^@/ || /XS:A:\\-/' | \
            samtools view -@ 1 -bS - | \
            samtools sort -@ 2 -o {output.minus_bam}

        samtools index {output.plus_bam}
        samtools index {output.minus_bam}
        """
