# Compute read counts across consecutive genomic bins.
# Used by ngs_12_cuttag_pe.
rule multiBamSummary:
    input:
        expand(os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}.bam"
            ), lib_id=IP_LIB_IDS)
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "09_count", "bins_10kb"), 
            npz = ".npz", counts = ".counts.tsv", 
            sf = ".scaleFactor.tsv")
    log:
        os.path.join(OUTPUT_DIR, "logs", "multiBamSummary_bins.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "multiBamSummary_bins.txt")
    threads: lambda wc: min(len(ALL_LIB_IDS), THREADS)
    conda: config["conda_env"]
    shell:
        """
        multiBamSummary bins -p {threads} -bs 10000 \
            --extendReads --samFlagInclude 64 -b {input} \
            --smartLabels --scalingFactors {output.sf} \
            --outRawCounts {output.counts} -o {output.npz} &> {log}
        """
