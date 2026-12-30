# Remove PCR duplicates.
# Used by ngs_11_wgbs.
rule bismark_rmdup:
    input:
        rules.bismark_align.output
    output:
        temp(os.path.join(OUTPUT_DIR, "03_align", "{sample}.deduplicated.bam"))
    params:
        outdir = os.path.join(OUTPUT_DIR, "03_align")
    log:
        os.path.join(OUTPUT_DIR, "logs", "bismark_rmdup.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bismark_rmdup.{sample}.txt")
    conda:
        config["conda_env"]
    shell:
        """
        deduplicate_bismark --bam --output_dir {params.outdir} \
            -o {wildcards.sample} {input} &> {log}
        """
