# Generate basic statistics for raw FASTQ files.
# Used by ngs_22_ripseq_pe.
rule seqkit:
    input:
        expand(os.path.join(INPUT_DIR, "{lib_id}_{read}.fq.gz"
            ), lib_id=LIB_IDS, read=["R1", "R2"])
    output:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv")
    threads: lambda wc: min(len(SAMPLES) * 2, 6)
    conda: config["conda_env"]
    shell:
        """
        seqkit stats -j {threads} -a -b -T --quiet {input} > {output}
        """
