# Used by ngs_21_rnaseq_pe, ngs_21_rnaseq_se.
rule stringtie_count:
    input:
        bam = os.path.join(OUTPUT_DIR, "07_stringtie", "{sample}.bam"),
        gtf = os.path.join(OUTPUT_DIR, "07_stringtie", "merge.gtf")
    output:
        outdir = directory(os.path.join(OUTPUT_DIR, "07_stringtie", "{sample}")),
        gtf = os.path.join(OUTPUT_DIR, "07_stringtie", "{sample}.count.gtf")
    params:
        strand = ("--rf" if LIB_STRAND == "fr_firststrand"
            else "--fr" if LIB_STRAND == "fr_secondstrand"
            else '')
    log:
        os.path.join(OUTPUT_DIR, "logs", "stringtie_count.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "stringtie_count.{sample}.txt")
    threads: THREADS
    conda: config["conda_env"]
    shell:
        """
        stringtie -p {threads} -e -G {input.gtf} {params.strand} \
            -b {output.outdir} -o {output.gtf} {input.bam} > {log} 2>&1
        """
