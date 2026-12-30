# Pairs specific IP library with its matching Input BAM.
# Used by ngs_22_ripseq_pe.
rule macs:
    input:
        ip_plus = os.path.join(
            OUTPUT_DIR, "04_bam", "{sample}_{ip_lib}_plus.bam"),
        ip_minus = os.path.join(
            OUTPUT_DIR, "04_bam", "{sample}_{ip_lib}_minus.bam"),
        input_plus = lambda wildcards: [
            os.path.join(
                OUTPUT_DIR, "04_bam", f"{wildcards.sample}_{ctrl}_plus.bam") 
            for ctrl in SAMPLE_MAP[wildcards.sample]["Input"]
        ],
        input_minus = lambda wildcards: [
            os.path.join(
                OUTPUT_DIR, "04_bam", f"{wildcards.sample}_{ctrl}_minus.bam") 
            for ctrl in SAMPLE_MAP[wildcards.sample]["Input"]
        ]
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "05_peaks", "{sample}_{ip_lib}"), 
            peaks = "_peaks.narrowPeak", summits = "_summits.bed")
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
    priority: 100
    conda: config["conda_env"]
    shell:
        """
        macs3 callpeak -f BAM --keep-dup {params.keepdup} -g {params.gsize} \
            -q {params.qvalue} --cutoff-analysis {params.bdg} {params.model} \
            -n {params.prefix}_plus -t {input.ip_plus} -c {input.input_plus} \
            --outdir {params.outdir} &> {log}
        macs3 callpeak -f BAM --keep-dup {params.keepdup} -g {params.gsize} \
            -q {params.qvalue} --cutoff-analysis {params.bdg} {params.model} \
            -n {params.prefix}_minus -t {input.ip_minus} -c {input.input_minus} \
            --outdir {params.outdir} &>> {log}

        cat <(awk 'BEGIN {{OFS="\t"}} {{ $6="+"; print }}' \
            {params.outdir}/{params.prefix}_plus_peaks.narrowPeak) \
            <(awk 'BEGIN {{OFS="\t"}} {{ $6="-"; print }}' \
            {params.outdir}/{params.prefix}_minus_peaks.narrowPeak) \
            > {output.peaks}
        cat <(awk 'BEGIN {{OFS="\t"}} {{ $6="+"; print }}' \
            {params.outdir}/{params.prefix}_plus_summits.bed) \
            <(awk 'BEGIN {{OFS="\t"}} {{ $6="-"; print }}' \
            {params.outdir}/{params.prefix}_minus_summits.bed) \
            > {output.summits}
        """
