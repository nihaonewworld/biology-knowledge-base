# Pairs specific IP library with its matching Input BAM.
# Used by ngs_12_cuttag_pe.
rule macs:
    input:
        os.path.join(OUTPUT_DIR, "04_bam", "{sample}_{ip_lib}.bam")
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "05_peaks", "{sample}_{ip_lib}"), 
            peaks = "_peaks.narrowPeak", 
            summits = "_summits.bed")
    params:
        gsize = config.get("macs_gsize", "hs"),
        keepdup = config.get("macs_keepdup", "all"),
        qvalue = config.get("macs_qvalue", 0.01),
        model = config.get("macs_model") or '',
        bdg = ("-B" if config.get("macs_bdg", True) else ''),
        outdir = os.path.join(OUTPUT_DIR, "05_peaks"),
        prefix = "{sample}_{ip_lib}"
    log:
        os.path.join(OUTPUT_DIR, "logs", "macs.{sample}_{ip_lib}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "macs.{sample}_{ip_lib}.txt")
    priority: 90
    conda: config["conda_env"]
    shell:
        """
        macs3 callpeak -f BAMPE --keep-dup {params.keepdup} -g {params.gsize} \
            -q {params.qvalue} --cutoff-analysis {params.bdg} {params.model} \
            -n {params.prefix} -t {input} --outdir {params.outdir} &> {log}
        """
