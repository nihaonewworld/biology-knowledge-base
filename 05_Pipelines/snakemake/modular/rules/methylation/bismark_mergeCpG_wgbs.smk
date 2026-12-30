# CpG aggregation
# Used by ngs_11_wgbs.
rule bismark_mergeCpG:
    input:
        rules.bismark_extractor.output.cpg
    output:
        os.path.join(
            OUTPUT_DIR, "04_bismark", 
            "{sample}.CpG_report.merged_CpG_evidence.cov.gz")
    params:
        index = os.path.join(GENOME, "index/bismark_index"),
        outdir = os.path.join(OUTPUT_DIR, "04_bismark")
    log:
        os.path.join(OUTPUT_DIR, "logs", "bismark_mergeCpG.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bismark_mergeCpG.{sample}.txt")
    threads: 1
    resources: mem_mb=4000
    conda:
        config["conda_env"]
    shell:
        """
        coverage2cytosine --merge_CpG --gzip --genome_folder {params.index} \
            --dir {params.outdir} -o {wildcards.sample} {input} &> {log}
        """
