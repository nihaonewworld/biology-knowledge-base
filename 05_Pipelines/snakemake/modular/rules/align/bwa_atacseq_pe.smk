# Align paired-end reads to the reference genome.
# Used by ngs_14_atacseq_pe.
rule bwa:
    input:
        multiext(
            os.path.join(OUTPUT_DIR, "02_clean", "{sample}"), 
            fq1 = "_R1.fq.gz", fq2 = "_R2.fq.gz")
    output:
        bam = temp(os.path.join(OUTPUT_DIR, "03_bwa", "{sample}.bam")),
        bai = os.path.join(OUTPUT_DIR, "03_bwa", "{sample}.bam.bai"),
        stats = os.path.join(OUTPUT_DIR, "03_bwa", "{sample}.stats.txt"),
        idxstats = os.path.join(OUTPUT_DIR, "03_bwa", "{sample}.idxstats.txt")
    params:
        index = os.path.join(GENOME, "index/bwa_index/genome"),
        align_params = config.get("align_params") or '',
    log:
        os.path.join(OUTPUT_DIR, "03_bwa", "{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bwa.{sample}.txt")
    priority: 100
    threads: THREADS + 1
    conda: config["conda_env"]
    shell:
        """
        bwa mem -t $(({threads} - 1)) {params.align_params} \
            -M {params.index} {input.fq1} {input.fq2} \
            2> {log} | samtools sort -@ 2 -o {output.bam}

        samtools index {output.bam} {output.bai}
        samtools stats {output.bam} > {output.stats}
        samtools idxstats {output.bam} > {output.idxstats}
        """
