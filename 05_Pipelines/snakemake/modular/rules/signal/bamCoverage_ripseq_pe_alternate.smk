# Convert BAM files to normalized BigWig coverage files.
# Used by ngs_22_ripseq_pe.
rule bamCoverage:
    input:
        os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}.bam")
    output:
        os.path.join(OUTPUT_DIR, "07_bigwig", "{lib_id}.bw")
    params:
        binSize = config.get("binSize", 10),
        normalize = config.get("normalize", "RPKM")
    log:
        os.path.join(OUTPUT_DIR, "logs", "bamCoverage.{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bamCoverage.{lib_id}.txt")
    priority: 50
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        bamCoverage -p {threads} -bs {params.binSize} \
            --normalizeUsing {params.normalize} \
            -b {input} -o {output} &> {log}
        """
