# Generate basic statistics for raw FASTQ files.
# Used by ngs_12_chipseq_se.
rule seqkit:
    input:
        expand(os.path.join(INPUT_DIR, "{lib_id}.fq.gz"), lib_id=LIB_IDS)
    output:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv")
    threads: lambda wc: min(len(LIB_IDS), 6)
    conda: config["conda_env"]
    shell:
        """
        seqkit stats -j {threads} -a -b -T --quiet {input} > {output}
        """
