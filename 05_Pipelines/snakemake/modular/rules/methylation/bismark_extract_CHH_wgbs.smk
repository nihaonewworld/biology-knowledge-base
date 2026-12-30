# Used by ngs_11_wgbs.
rule bismark_extract_CHH:
    input:
        rules.bismark_extractor.output.chh
    output:
        os.path.join(OUTPUT_DIR, "04_bismark", "{sample}.CHH.gz.bismark.cov.gz")
    params:
        outdir = os.path.join(OUTPUT_DIR, "04_bismark")
    log:
        os.path.join(OUTPUT_DIR, "logs", "bismark2bedGraph_CHH.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bismark2bedGraph_CHH.{sample}.txt")
    threads: 1
    resources: mem_mb=4000
    conda:
        config["conda_env"]
    shell:
        """
        bismark2bedGraph --CX --buffer_size 60G --dir ${params.outdir} \
            -o {wildcards.sample}.CHG {input} &> {log}
        """
