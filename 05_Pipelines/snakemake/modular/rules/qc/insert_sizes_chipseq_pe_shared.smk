# Calculate and plot the fragment size distribution.
# Used by ngs_12_chipseq_pe, ngs_12_chipseq_se, ngs_22_ripseq_pe.
rule insert_sizes:
    input:
        expand(os.path.join(
            OUTPUT_DIR, "04_bam", "{lib_id}.bam"), lib_id=LIB_IDS)
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "01_stats", "fragment_size"), 
            table = ".tsv", summary = ".summary.tsv", plot = ".histogram.png")
    params:
        prefix = LIB_IDS
    log:
        os.path.join(OUTPUT_DIR, "logs", "bamPEFragmentSize.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bamPEFragmentSize.txt")
    threads: lambda wc: min(len(LIB_IDS) * 2, 6)
    conda: config["conda_env"]
    shell:
        """
        bamPEFragmentSize -p {threads} --maxFragmentLength 1000 \
            -b {input} --samplesLabel {params.prefix} \
            -T "Fragment Size Distribution" \
            -hist {output.plot} --table {output.summary} \
            --outRawFragmentLengths {output.table} &> {log}
        """
