# Aggregate results from bioinformatics analyses
# Used by ngs_12_chipseq_pe, ngs_12_chipseq_se, ngs_22_ripseq_pe.
rule multiqc:
    input:
        PIPELINE_TARGETS
    output:
        os.path.join(OUTPUT_DIR, "multiqc_report.html")
    params:
        outdir = OUTPUT_DIR
    log:
        os.path.join(OUTPUT_DIR, "logs", "multiqc.log")
    conda: config["conda_env"]
    shell:
        """
        multiqc {params.outdir} -f -x logs -o {params.outdir} &> {log}
        """
