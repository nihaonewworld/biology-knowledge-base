# Used by ngs_12_chipseq_pe.
rule fingerprint:
    input:
        expand(os.path.join(
            OUTPUT_DIR, "04_bam", "{lib_id}.bam"), lib_id=LIB_IDS)
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "01_stats", "fingerprint"), 
            table = ".tsv", plot = ".png")
    params:
        prefix = LIB_IDS
    log:
        os.path.join(OUTPUT_DIR, "logs", "plotFingerprint.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "plotFingerprint.txt")
    threads: lambda wc: min(len(LIB_IDS) * 2, 6)
    conda: config["conda_env"]
    shell:
        """
        plotFingerprint -p {threads} --numberOfSamples 500000 \
            -b {input} --smartLabels --samFlagInclude 64 --skipZeros \
            -T "Fingerprints of Different Library" \
            --plotFile {output.plot} \
            --outRawCounts {output.table} &> {log}
        """
