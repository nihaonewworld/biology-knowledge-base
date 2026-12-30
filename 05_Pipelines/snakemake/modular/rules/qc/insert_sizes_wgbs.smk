# Calculate and plot the fragment size distribution.
# Used by ngs_11_wgbs.
rule insert_sizes:
    input:
        expand(
            os.path.join(OUTPUT_DIR, "03_align", "{sample}.deduplicated.bam") if REMOVE_DUPS 
            else os.path.join(OUTPUT_DIR, "03_align", "{sample}_bismark_bt2_pe.bam"), 
            sample=SAMPLES)
    output:
        multiext(
            os.path.join(OUTPUT_DIR, "01_stats", "fragment_size"), 
            table = ".tsv", summary = ".summary.tsv", 
            plot = ".histogram.png")
    params:
        prefix = " ".join(SAMPLES),
    log:
        os.path.join(OUTPUT_DIR, "logs", "bamPEFragmentSize.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bamPEFragmentSize.txt")
    threads: lambda wc: min(len(SAMPLES) * 2, 6)
    conda: config["conda_env"]
    shell:
        """
        bamPEFragmentSize -p {threads} --maxFragmentLength 1000 \
            -b {input} --samplesLabel {params.prefix} \
            -T "Fragment Size Distribution" \
            -hist {output.plot} --table {output.summary} \
            --outRawFragmentLengths {output.table} &> {log}
        """
