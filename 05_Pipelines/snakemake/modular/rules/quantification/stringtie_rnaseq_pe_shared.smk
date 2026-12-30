# Used by ngs_21_rnaseq_pe, ngs_21_rnaseq_se.
rule stringtie:
    input:
        bam = BAM
    output:
        bam = os.path.join(OUTPUT_DIR, "07_stringtie", "{sample}.bam"),
        gtf = os.path.join(OUTPUT_DIR, "07_stringtie", "{sample}.gtf")
    params:
        gtf = os.path.join(GENOME, "index/genome.gtf"),
        strand = ("--rf" if LIB_STRAND == "fr_firststrand"
            else "--fr" if LIB_STRAND == "fr_secondstrand"
            else '')
    log:
        os.path.join(OUTPUT_DIR, "logs", "stringtie.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "stringtie.{sample}.txt")
    threads: THREADS + 1
    conda: config["conda_env"]
    shell:
        """
        samtools sort -@ 1 -O bam -o {output.bam} {input}
        stringtie -p $(({threads} - 1)) -G {params.gtf} {params.strand} \
            -o {output.gtf} {output.bam} &>> {log}
        """
