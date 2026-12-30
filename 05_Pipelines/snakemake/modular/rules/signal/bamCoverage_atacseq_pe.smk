# Convert BAM files to normalized BigWig coverage files.
# Used by ngs_14_atacseq_pe.
rule bamCoverage:
    input:
        rules.picard.output.bam
    output:
        os.path.join(OUTPUT_DIR, "07_bigwig", "{sample}.bw")
    params:
        binSize = config.get("binSize", 10),
        normalize = config.get("normalize", "RPKM")
    log:
        os.path.join(OUTPUT_DIR, "logs", "bamCoverage.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bamCoverage.{sample}.txt")
    priority: 50
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        bamCoverage -p {threads} -bs {params.binSize} --exactScaling \
            --normalizeUsing {params.normalize} --extendReads \
            -b {input} -o {output} &> {log}
        """
