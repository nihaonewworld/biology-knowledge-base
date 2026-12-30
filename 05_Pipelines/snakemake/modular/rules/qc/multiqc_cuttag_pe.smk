# Aggregate results from bioinformatics analyses
# Used by ngs_12_cuttag_pe.
rule multiqc:
    input:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv"),
        TARGET_FASTQC,
        os.path.join(OUTPUT_DIR, "01_stats", "fragment_size.tsv"),
        os.path.join(OUTPUT_DIR, "01_stats", "fingerprint.tsv"),
        TARGET_PEAKS,
        TARGET_FRIP,
        TARGET_MOTIFS,
        expand(os.path.join(OUTPUT_DIR, "07_bigwig", "{lib_id}.bw"
            ), lib_id=ALL_LIB_IDS),
        expand(os.path.join(OUTPUT_DIR, "08_deeptools", "{lib_id}.TSS.png"
            ), lib_id=ALL_LIB_IDS),
        expand(os.path.join(OUTPUT_DIR, "08_deeptools", "{lib_id}.Genebody.png"
            ), lib_id=ALL_LIB_IDS),
        os.path.join(OUTPUT_DIR, "09_count", "bins_10kb.counts.tsv")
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
