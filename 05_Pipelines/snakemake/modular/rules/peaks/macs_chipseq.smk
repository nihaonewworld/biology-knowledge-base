# Call IP peaks with the control selected by the workflow.
rule macs:
    input:
        ip_bam = os.path.join(OUTPUT_DIR, "04_bam", MACS_SAMPLE_PATTERN + ".bam"),
        control_bam = get_macs_control
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "05_peaks", MACS_SAMPLE_PATTERN), 
            peaks = "_peaks.narrowPeak", summits = "_summits.bed")
    params:
        sample = MACS_SAMPLE_PATTERN,
        bam_format = MACS_BAM_FORMAT,
        gsize = config.get("macs_gsize", "hs"),
        keepdup = config.get("macs_keepdup", "all"),
        qvalue = config.get("macs_qvalue", 0.01),
        model = config.get("macs_model") or '',
        bdg = ("-B" if config.get("macs_bdg", True) else ''),
        outdir = os.path.join(OUTPUT_DIR, "05_peaks")
    log:
        os.path.join(OUTPUT_DIR, "logs", f"macs.{MACS_SAMPLE_PATTERN}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", f"macs.{MACS_SAMPLE_PATTERN}.txt")
    priority: 90
    conda: config["conda_env"]
    shell:
        """
        macs3 callpeak -f {params.bam_format} --keep-dup {params.keepdup} -g {params.gsize} \
            -q {params.qvalue} --cutoff-analysis {params.bdg} {params.model} \
            -n {params.sample} -t {input.ip_bam} -c {input.control_bam} \
            --outdir {params.outdir} &> {log}
        """
