# Generate basic statistics for raw FASTQ files.
# Used by ngs_21_rnaseq_se, ngs_24_riboseq_se.
rule seqkit:
    input:
        expand(os.path.join(INPUT_DIR, "{sample}.fq.gz"), sample=SAMPLES)
    output:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv")
    threads: lambda wc: min(len(SAMPLES), 4)
    conda: config["conda_env"]
    shell:
        """
        seqkit stats -j {threads} -a -b -T --quiet {input} >{output}
        """
