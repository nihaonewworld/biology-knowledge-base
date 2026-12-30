# Quantify transcript abundance usingc Kallisto.
# Used by ngs_21_rnaseq_se.
rule kallisto:
    input:
        READS
    output:
        directory(os.path.join(OUTPUT_DIR, "05_kallisto", "{sample}"))
    params:
        index = os.path.join(GENOME, "index/kallisto_index/transcriptome"),
        strand = ("--rf-stranded" if LIB_STRAND == "fr_firststrand"
            else "--fr-stranded" if LIB_STRAND == "fr_secondstrand"
            else '')
    log:
        os.path.join(OUTPUT_DIR, "05_kallisto", "{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "kallisto.{sample}.txt")
    threads: THREADS
    conda: config["conda_env"]
    shell:
        """
        kallisto quant -t {threads} -i {params.index} {params.strand} \
            --single -l 200 -s 30 -o {output} {input} &> {log}
        """
