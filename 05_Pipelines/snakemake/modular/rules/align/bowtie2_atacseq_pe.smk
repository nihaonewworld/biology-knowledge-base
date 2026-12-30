# Align paired-end reads to the reference genome.
# Used by ngs_14_atacseq_pe.
rule bowtie2:
    input:
        multiext(
            os.path.join(OUTPUT_DIR, "02_clean", "{sample}"), 
            fq1 = "_R1.fq.gz", fq2 = "_R2.fq.gz")
    output:
        bam = temp(os.path.join(OUTPUT_DIR, "03_align", "{sample}.bam")),
        bai = os.path.join(OUTPUT_DIR, "03_align", "{sample}.bam.bai"),
        stats = os.path.join(OUTPUT_DIR, "03_align", "{sample}.stats.txt"),
        idxstats = os.path.join(OUTPUT_DIR, "03_align", "{sample}.idxstats.txt")
    params:
        index = os.path.join(GENOME, "index/bowtie2_index/genome"),
        align_params = config.get("align_params") or '',
    log:
        os.path.join(OUTPUT_DIR, "03_align", "{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bowtie2.{sample}.txt")
    priority: 100
    threads: THREADS + 1
    conda: config["conda_env"]
    shell:
        """
        bowtie2 -p $(({threads} - 1)) {params.align_params} \
            -I 25 -X 1000 --no-mixed --no-discordant \
            -x {params.index} -1 {input.fq1} -2 {input.fq2} \
            2> {log} | samtools sort -@ 2 -o {output.bam}

        samtools index {output.bam} {output.bai}
        samtools stats {output.bam} > {output.stats}
        samtools idxstats {output.bam} > {output.idxstats}
        """
