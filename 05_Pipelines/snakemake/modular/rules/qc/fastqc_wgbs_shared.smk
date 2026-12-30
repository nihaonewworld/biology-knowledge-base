# Perform quality control checks on clean reads.
# Used by ngs_11_wgbs, ngs_14_atacseq_pe, ngs_21_rnaseq_pe.
rule fastqc:
    input:
        multiext(
            os.path.join(OUTPUT_DIR, "02_clean", "{sample}"), 
            fq1 = "_R1.fq.gz", fq2 = "_R2.fq.gz")
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "02_clean", "{sample}"), 
            "_R1_fastqc.html", "_R2_fastqc.html")
    params:
        outdir = os.path.join(OUTPUT_DIR, "02_clean")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "fastqc.{sample}.txt")
    threads: 2
    conda: config["conda_env"]
    shell:
        """
        fastqc -t {threads} -q -o {params.outdir} {input.fq1} {input.fq2}
        """
