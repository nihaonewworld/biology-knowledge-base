# Generate basic statistics for raw FASTQ files.
# Used by scs_01_smartseq2.
rule seqkit:
    input:
        expand(os.path.join(INPUT_DIR, "{sample}.fq.gz"), sample=SAMPLES)
    output:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv")
    threads: lambda wc: min(len(SAMPLES), 6)
    conda: config["conda_env"]
    shell:
        """
        seqkit stats -j {threads} -a -b -T --quiet {input} >{output}
        """
