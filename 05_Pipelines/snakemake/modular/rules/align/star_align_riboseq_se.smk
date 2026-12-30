# Align cleaned reads to the reference genome.
# Used by ngs_24_riboseq_se.
rule star_align:
    input:
        READS
    output:
        os.path.join(OUTPUT_DIR, "03_align", "{sample}.Aligned.out.bam")
    params:
        index = os.path.join(GENOME, "index/star_index"),
        prefix = os.path.join(OUTPUT_DIR, "03_align", "{sample}."),
        align_params = config.get("align_params") or '',
        tmp_dir = os.path.expanduser("~/tmp/STAR_{sample}")
    log:
        os.path.join(OUTPUT_DIR, "logs", "star.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "star.{sample}.txt")
    priority: 100
    threads: 8
    conda: config["conda_env"]
    shell:
        """
        STAR --runThreadN {threads} --genomeDir {params.index} \
            --readFilesIn {input} {params.align_params} \
            --alignEndsType EndToEnd --outFilterMultimapNmax 1 \
            --outSAMattributes All --outSAMtype BAM Unsorted \
            --readFilesCommand zcat --quantMode TranscriptomeSAM \
            --outFilterScoreMinOverLread 0.33 \
            --outFilterMatchNminOverLread 0.33 \
            --outTmpDir {params.tmp_dir} \
            --outFileNamePrefix {params.prefix} &> {log}
        """
