# Splitting bam based on strand specificity
# Used by ngs_22_ripseq_pe.
rule samtools_split:
    input:
        os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}.bam")
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}"), 
            plus_bam = "_plus.bam", minus_bam = "_minus.bam")
    params:
        p1 = ("-f 80" if LIB_STRAND == "fr_firststrand" else "-f 64 -F 16"),
        p2 = ("-f 128 -F 16" if LIB_STRAND == "fr_firststrand" else "-f 144"),
        m1 = ("-f 64 -F 16" if LIB_STRAND == "fr_firststrand" else "-f 80"),
        m2 = ("-f 144" if LIB_STRAND == "fr_firststrand" else "-f 128 -F 16")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "samtools_split.{lib_id}.txt")
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        echo "Using FLAG-based splitting method..."
        samtools merge -u - \
            <(samtools view -@ 1 -b {params.p1} {input}) \
            <(samtools view -@ 1 -b {params.p2} {input}) | \
            samtools sort -@ 2 -o {output.plus_bam}

        samtools merge -u - \
            <(samtools view -@ 1 -b {params.m1} {input}) \
            <(samtools view -@ 1 -b {params.m2} {input}) | \
            samtools sort -@ 2 -o {output.minus_bam}

        samtools index {output.plus_bam}
        samtools index {output.minus_bam}
        """
