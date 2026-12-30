# Aggregate results from bioinformatics analyses
# Used by ngs_11_wgbs.
rule multiqc:
    input:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        expand(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R1_fastqc.html"
            ), sample=SAMPLES),
        os.path.join(OUTPUT_DIR, "01_stats", "fragment_size.tsv"),
        expand(os.path.join(
            OUTPUT_DIR, "04_bismark", "{sample}.bismark.cov.gz"
            ), sample=SAMPLES),
        expand(os.path.join(
            OUTPUT_DIR, "04_bismark", "{sample}.CpG_report.merged_CpG_evidence.cov.gz"
            ), sample=SAMPLES),
        expand(os.path.join(
            OUTPUT_DIR, "04_bismark", "{sample}.CHG.gz.bismark.cov.gz"
            ), sample=SAMPLES) if config.get("output_no_cpg", False) else [],
        expand(os.path.join(
            OUTPUT_DIR, "04_bismark", "{sample}.CHH.gz.bismark.cov.gz"
            ), sample=SAMPLES) if config.get("output_no_cpg", False) else [],
        expand(os.path.join(OUTPUT_DIR, "05_bigwig", "{sample}.bw"
            ), sample=SAMPLES),
        expand(os.path.join(OUTPUT_DIR, "06_deeptools", "{sample}.TSS.png"
            ), sample=SAMPLES),
        expand(os.path.join(OUTPUT_DIR, "06_deeptools", "{sample}.Genebody.png"
            ), sample=SAMPLES)
    output:
        os.path.join(OUTPUT_DIR, "multiqc_report.html")
    params:
        outdir = OUTPUT_DIR
    log:
        os.path.join(OUTPUT_DIR, "logs", "multiqc.log")
    conda: config["conda_env"]
    shell:
        """
        multiqc {params.outdir} -f -x logs -o {params.outdir} > {log} 2>&1
        """
