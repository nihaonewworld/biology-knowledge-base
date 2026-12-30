# Call high-confidence accessible regions (peaks) from ATAC-seq
# Used by ngs_14_atacseq_pe.
rule hmmratac:
    input:
        rules.picard.output.bam
    output:
        os.path.join(OUTPUT_DIR, "05_hmmratac", 
            "{sample}_accessible_regions.narrowPeak")
    params:
        outdir = os.path.join(OUTPUT_DIR, "05_hmmratac"),
    log:
        os.path.join(OUTPUT_DIR, "logs", "hmmratac.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "hmmratac.{sample}.txt")
    threads: 4
    resources: mem_mb = 10000
    conda: config["conda_env"]
    shell:
        """
        export OMP_NUM_THREADS={threads}
        export MKL_NUM_THREADS={threads}
        export OPENBLAS_NUM_THREADS=1

        macs3 hmmratac -f BAMPE -c 1.2 -n {wildcards.sample}  \
            --binsize 10 -u 20 -l 10 --hmm-type gaussian \
            -i {input} --outdir {params.outdir} &> {log}
        """
