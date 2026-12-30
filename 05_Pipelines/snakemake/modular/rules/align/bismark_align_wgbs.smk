# Align paired-end reads to the reference genome.
# Used by ngs_11_wgbs.
rule bismark_align:
    input:
        multiext(
            os.path.join(OUTPUT_DIR, "02_clean", "{sample}"), 
            fq1 = "_R1.fq.gz", fq2 = "_R2.fq.gz")
    output:
        temp(os.path.join(OUTPUT_DIR, "03_align", "{sample}_bismark_bt2_pe.bam"))
    params:
        index = os.path.join(GENOME, "index/bismark_index"),
        align_params = config.get("align_params") or '',
        outdir = os.path.join(OUTPUT_DIR, "03_align")
    log:
        os.path.join(OUTPUT_DIR, "logs", "bismark_align.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bismark_align.{sample}.txt")
    priority: 100
    threads: 12
    resources: mem_mb=40000
    conda: config["conda_env"]
    shell:
        """
        bismark --parallel 4 --bowtie2 --bam --nucleotide_coverage \
            --genome {params.index} --temp_dir {params.outdir} \
            {params.align_params} -1 {input.fq1} -2 {input.fq2} \
            -o {params.outdir} &> {log}

        for file in {params.outdir}/{wildcards.sample}*bismark*
        do
            new=$(sed -E 's/_R1//' <<< "$file")
            mv "$file" $new
        done
        """
