# Align cleaned reads to the reference genome.
# Used by scs_01_smartseq2.
rule star_align:
    input:
        os.path.join(OUTPUT_DIR, "02_clean", "{sample}.fq.gz")
    output:
        os.path.join(OUTPUT_DIR, "03_align", "{sample}.Aligned.out.bam")
    params:
        index = (os.path.join(GENOME, "index/star_ercc_index") 
            if config.get("ercc", False) 
            else os.path.join(GENOME, "index/star_index")),
        prefix = os.path.join(OUTPUT_DIR, "03_align", "{sample}."),
        align_params = config.get("align_params") or '',
        tmp_dir = os.path.expanduser("~/tmp/STAR_{sample}")
    log:
        os.path.join(OUTPUT_DIR, "logs", "star.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "star.{sample}.txt")
    priority: 100
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        STAR --runThreadN {threads} --genomeDir {params.index} \
            --readFilesIn {input} {params.align_params} \
            --outSAMattributes All --outSAMtype BAM Unsorted \
            --readFilesCommand zcat --outTmpDir {params.tmp_dir} \
            --genomeLoad LoadAndKeep --outFilterMultimapNmax 1 \
            --outFilterScoreMinOverLread 0.33 \
            --outFilterMatchNminOverLread 0.33 \
            --outFileNamePrefix {params.prefix} &> {log}
        """
