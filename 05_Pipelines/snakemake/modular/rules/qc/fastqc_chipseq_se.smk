# Perform quality control checks on clean reads.
# Used by ngs_12_chipseq_se.
rule fastqc:
    input:
        os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}.fq.gz")
    output:
        os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_fastqc.html")
    params:
        outdir = os.path.join(OUTPUT_DIR, "02_clean")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "fastqc.{lib_id}.txt")
    threads: 1
    conda: config["conda_env"]
    shell:
        """
        fastqc -t {threads} -q -o {params.outdir} {input}
        """
