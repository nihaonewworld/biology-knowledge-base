# Perform quality control checks on clean reads.
# Used by ngs_21_rnaseq_se, ngs_24_riboseq_se.
rule fastqc:
    input:
        os.path.join(OUTPUT_DIR, "02_clean", "{sample}.fq.gz")
    output:
        os.path.join(OUTPUT_DIR, "02_clean", "{sample}_fastqc.html")
    params:
        outdir = os.path.join(OUTPUT_DIR, "02_clean")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "fastqc.{sample}.txt")
    threads: 1
    conda: config["conda_env"]
    shell:
        """
        fastqc -t {threads} -q -o {params.outdir} {input}
        """
