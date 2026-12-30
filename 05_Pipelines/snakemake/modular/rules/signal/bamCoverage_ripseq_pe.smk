# Convert BAM files to normalized BigWig coverage files.
# Used by ngs_22_ripseq_pe.
rule bamCoverage:
    input:
        plus_bam = os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}_plus.bam"),
        minus_bam = os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}_minus.bam")
    output:
        plus_bw = os.path.join(OUTPUT_DIR, "07_bigwig", "{lib_id}_plus.bw"),
        minus_bw = os.path.join(OUTPUT_DIR, "07_bigwig", "{lib_id}_minus.bw")
    params:
        binSize = config.get("binSize", 10),
        normalize = config.get("normalize", "RPKM")
    log:
        plus = os.path.join(OUTPUT_DIR, "logs", "bamCoverage.{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bamCoverage.{lib_id}.txt")
    priority: 50
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        bamCoverage -p {threads} -bs {params.binSize} \
            --normalizeUsing {params.normalize} \
            -b {input.plus_bam} -o {output.plus_bw} &> {log}
        bamCoverage -p {threads} -bs {params.binSize} \
            --normalizeUsing {params.normalize} \
            -b {input.minus_bam} -o {output.minus_bw} &>> {log}
        """
