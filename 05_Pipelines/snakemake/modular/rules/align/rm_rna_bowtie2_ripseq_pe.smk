# Remove rRNA reads using Bowtie2 (if enabled)
# Used by ngs_22_ripseq_pe.
rule rm_rna_bowtie2:
    input:
        fq1 = os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_R1.fq.gz"),
        fq2 = os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}_R2.fq.gz")
    output:
        fq1 = temp(os.path.join(
            OUTPUT_DIR, "02_clean_remove", "{lib_id}_R1.fq.gz")),
        fq2 = temp(os.path.join(
            OUTPUT_DIR, "02_clean_remove", "{lib_id}_R2.fq.gz")),
        bam = temp(os.path.join(
            OUTPUT_DIR, "02_clean_remove", "{lib_id}.rRNA.bam"))
    params:
        index = lambda wc: os.path.join(
            GENOME, f"index/bowtie2_index/{config.get("rm_rna_type", "rrna")}"),
        prefix = os.path.join(OUTPUT_DIR, "02_clean_remove", "{lib_id}_R%.fq.gz")
    log:
        os.path.join(OUTPUT_DIR, "02_clean_remove", "{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bowtie2.{lib_id}.txt")
    threads: THREADS + 1
    conda: config["conda_env"]
    shell:
        """
        bowtie2 -p $(({threads} - 1)) -x {params.index} \
            --no-unal --un-conc-gz {params.prefix} \
            -1 {input.fq1} -2 {input.fq2} 2> {log} | \
            samtools view -@ 1 -b -o {output.bam}
        """
