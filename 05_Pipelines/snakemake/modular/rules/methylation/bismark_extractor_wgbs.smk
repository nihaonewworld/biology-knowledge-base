# methylation extraction.
# Used by ngs_11_wgbs.
rule bismark_extractor:
    input:
        rules.bismark_rmdup.output if REMOVE_DUPS else rules.bismark_align.output
    output:
        cpg = os.path.join(OUTPUT_DIR, "04_bismark", "{sample}.bismark.cov.gz"),
        chg = os.path.join(OUTPUT_DIR, "04_bismark", "CHG_context_{sample}.txt.gz"),
        chh = os.path.join(OUTPUT_DIR, "04_bismark", "CHH_context_{sample}.txt.gz")
    params:
        index = os.path.join(GENOME, "index/bismark_index"),
        rrbs = (
            "--ignore 3 --ignore_r2 3 --ignore_3prime 2 --ignore_3prime_r2 2" 
            if IS_RRBS else ''),
        bufferSize = ("20G" if IS_RRBS else "60G"),
        outdir = os.path.join(OUTPUT_DIR, "04_bismark")
    log:
        os.path.join(OUTPUT_DIR, "logs", "bismark_extractor.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "bismark_extractor.{sample}.txt")
    threads: 6
    conda:
        config["conda_env"]
    shell:
        """
        bismark_methylation_extractor --parallel 2 --paired-end \
            --comprehensive --no_overlap --bedGraph --counts \
            --gzip --buffer_size {params.bufferSize} \
            {params.rrbs} --genome_folder {params.index} \
            -o {params.outdir} {input} &> {log}

        for file in {params.outdir}/*{wildcards.sample}*
        do
            new=$(sed -E 's/\\.deduplicated//; s/_bismark_bt2_pe//' <<< "$file")
            mv "$file" $new
        done
        """
