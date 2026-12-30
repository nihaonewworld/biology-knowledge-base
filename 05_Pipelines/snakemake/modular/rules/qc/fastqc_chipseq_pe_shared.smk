# Perform quality control checks on clean reads.
# Used by ngs_12_chipseq_pe, ngs_22_ripseq_pe.
rule fastqc:
    input:
        fq1 = os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_R1.fq.gz"),
        fq2 = os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_R2.fq.gz")
    output:
        os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_R1_fastqc.html"),
        os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_R2_fastqc.html")
    params:
        outdir = os.path.join(OUTPUT_DIR, "02_clean")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "fastqc.{lib_id}.txt")
    threads: 2
    conda: config["conda_env"]
    shell:
        """
        fastqc -t {threads} -q -o {params.outdir} {input.fq1} {input.fq2}
        """
