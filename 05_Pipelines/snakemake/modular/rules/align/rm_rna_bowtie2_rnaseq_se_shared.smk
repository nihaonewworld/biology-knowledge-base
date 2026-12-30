# Remove rRNA reads using Bowtie2 (if enabled)
# Used by ngs_21_rnaseq_se, ngs_24_riboseq_se.
rule rm_rna_bowtie2:
    input:
        os.path.join(OUTPUT_DIR, "02_clean", "{sample}.fq.gz")
    output:
        fq = temp(os.path.join(OUTPUT_DIR, "02_clean_remove", "{sample}.fq.gz")),
        bam = temp(os.path.join(OUTPUT_DIR, "02_clean_remove", "{sample}.rRNA.bam"))
    params:
        index = lambda wc: os.path.join(
            GENOME, f"index/bowtie2_index/{config.get("rna_type", "rrna")}")
    log:
        os.path.join(OUTPUT_DIR, "02_clean_remove", "{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bowtie2.{sample}.txt")
    threads: THREADS + 1
    conda: config["conda_env"]
    shell:
        """
        bowtie2 -p $(({threads} - 1)) -x {params.index} \
            --no-unal --un-gz {output.fq} -U {input} 2> {log} | \
            samtools view -@ 1 -b -o {output.bam}
        """
