# Align paired-end reads to the reference genome.
# Used by ngs_12_chipseq_se.
rule bowtie2:
    input:
        os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}.fq.gz")
    output:
        bam = temp(os.path.join(OUTPUT_DIR, "03_align", "{lib_id}.bam")),
        bai = os.path.join(OUTPUT_DIR, "03_align", "{lib_id}.bam.bai"),
        stats = os.path.join(OUTPUT_DIR, "03_align", "{lib_id}.stats.txt"),
        idxstats = os.path.join(OUTPUT_DIR, "03_align", "{lib_id}.idxstats.txt")
    params:
        index = os.path.join(GENOME, "index/bowtie2_index/genome"),
        align_params = config.get("align_params") or '',
    log:
        os.path.join(OUTPUT_DIR, "03_align", "{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bowtie2.{lib_id}.txt")
    priority: 100
    threads: THREADS + 1
    conda: config["conda_env"]
    shell:
        """
        bowtie2 -p $(({threads} - 1)) {params.align_params} \
            -x {params.index} -U {input} 2> {log} | \
            samtools sort -@ 2 -o {output.bam}

        samtools index {output.bam} {output.bai}
        samtools stats {output.bam} > {output.stats}
        samtools idxstats {output.bam} > {output.idxstats}
        """
