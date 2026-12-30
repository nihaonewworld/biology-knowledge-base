# Align paired-end reads to the reference genome.
# Used by ngs_12_chipseq_se.
rule bwa:
    input:
        os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}.fq.gz")
    output:
        bam = temp(os.path.join(OUTPUT_DIR, "03_bwa", "{lib_id}.bam")),
        bai = os.path.join(OUTPUT_DIR, "03_bwa", "{lib_id}.bam.bai"),
        stats = os.path.join(OUTPUT_DIR, "03_bwa", "{lib_id}.stats.txt"),
        idxstats = os.path.join(OUTPUT_DIR, "03_bwa", "{lib_id}.idxstats.txt")
    params:
        index = os.path.join(GENOME, "index/bwa_index/genome"),
        align_params = config.get("align_params") or '',
    log:
        os.path.join(OUTPUT_DIR, "03_bwa", "{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bwa.{lib_id}.txt")
    priority: 100
    threads: THREADS + 1
    conda: config["conda_env"]
    shell:
        """
        bwa mem -t $(({threads} - 1)) {params.align_params} \
            -M {params.index} {input} 2> {log} | \
            samtools sort -@ 2 -o {output.bam}

        samtools index {output.bam} {output.bai}
        samtools stats {output.bam} > {output.stats}
        samtools idxstats {output.bam} > {output.idxstats}
        """
