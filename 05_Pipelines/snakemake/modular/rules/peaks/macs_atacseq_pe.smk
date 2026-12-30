# Call enrichment peaks (protein-DNA binding sites or open chromatin)
# Used by ngs_14_atacseq_pe.
rule macs:
    input:
        rules.picard.output.bam
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "05_peaks", "{sample}"), 
            peaks = "_peaks.narrowPeak", 
            summits = "_summits.bed")
    params:
        gsize = config.get("macs_gsize", "hs"),
        keepdup = config.get("macs_keepdup", "all"),
        qvalue = config.get("macs_qvalue", 0.01),
        model = config.get("macs_model") or '',
        bdg = ("-B" if config.get("macs_bdg", True) else ''),
        outdir = os.path.join(OUTPUT_DIR, "05_peaks")
    log:
        os.path.join(OUTPUT_DIR, "logs", "macs.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "macs.{sample}.txt")
    priority: 90
    conda: config["conda_env"]
    shell:
        """
        macs3 callpeak -f BAMPE --keep-dup {params.keepdup} -g {params.gsize} \
            -q {params.qvalue} --cutoff-analysis {params.bdg} {params.model} \
            -n {wildcards.sample} -t {input} --outdir {params.outdir} &> {log}
        """
