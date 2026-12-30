# Quantify transcript abundance using Salmon.
# Used by ngs_21_rnaseq_pe.
rule salmon:
    input:
        fq1 = READS_R1,
        fq2 = READS_R2
    output:
        directory(os.path.join(OUTPUT_DIR, "05_salmon", "{sample}"))
    params:
        index = os.path.join(GENOME, "index/salmon_index"),
        strand = ("-l ISR" if LIB_STRAND == "fr_firststrand"
            else "-l ISF" if LIB_STRAND == "fr_secondstrand"
            else "-l IU")
    log:
        os.path.join(OUTPUT_DIR, "05_salmon", "{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "salmon.{sample}.txt")
    threads: THREADS
    conda: config["conda_env"]
    shell:
        """
        salmon quant -p {threads} -i {params.index} -l A --gcBias \
            -1 {input.fq1} -2 {input.fq2} -o {output} &> {log}
        """
