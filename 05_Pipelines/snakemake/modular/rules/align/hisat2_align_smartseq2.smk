# Align cleaned reads to the reference genome.
# Used by scs_01_smartseq2.
rule hisat2_align:
    input:
        os.path.join(OUTPUT_DIR, "02_clean", "{sample}.fq.gz")
    output:
        bam = os.path.join(OUTPUT_DIR, "03_align", "{sample}.bam"),
        summary = os.path.join(OUTPUT_DIR, "03_align", "{sample}.summary")
    params:
        index = os.path.join(GENOME, "index/hisat2_index/genome"),
        strand = ("--rna-strandness RF" if LIB_STRAND == "fr_firststrand"
            else "--rna-strandness FR" if LIB_STRAND == "fr_secondstrand"
            else ''),
        align_params = config.get("align_params") or ''
    log:
        os.path.join(OUTPUT_DIR, "logs", "hisat2.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "hisat2.{sample}.txt")
    priority: 100
    threads: THREADS + 1
    conda: config["conda_env"]
    shell:
        """
        hisat2 -p $(({threads} - 1)) -x {params.index} \
            {params.strand} {params.align_params} -U {input} \
            --new-summary --summary-file {output.summary} 2> {log} | \
            samtools sort -@ 1 -n -O bam -o {output.bam}
        """
