# Generate basic statistics for raw FASTQ files.
# Used by ngs_11_wgbs, ngs_14_atacseq_pe, ngs_21_rnaseq_pe.
rule seqkit:
    input:
        expand(os.path.join(INPUT_DIR, "{sample}_{read}.fq.gz"
            ), sample=SAMPLES, read=["R1", "R2"])
    output:
        os.path.join(OUTPUT_DIR, "01_stats", "raw_reads.stats.tsv")
    threads: lambda wc: min(len(SAMPLES) * 2, 4)
    conda: config["conda_env"]
    shell:
        """
        seqkit stats -j {threads} -a -b -T --quiet {input} >{output}
        """
