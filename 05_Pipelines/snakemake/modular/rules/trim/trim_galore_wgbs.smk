# Remove adapters and low-quality bases. Processes all libraries.
# Used by ngs_11_wgbs.
rule trim_galore:
    input:
        multiext(
            os.path.join(INPUT_DIR, "{sample}"), 
            fq1 = "_R1.fq.gz", fq2 = "_R2.fq.gz")
    output:
        fq1 = temp(os.path.join(OUTPUT_DIR, "02_clean", 
            "{sample}_R1" + ("_trimmed" if TRIM_NUGEN else "") + ".fq.gz")),
        fq2 = temp(os.path.join(OUTPUT_DIR, "02_clean",
            "{sample}_R2" + ("_trimmed" if TRIM_NUGEN else "") + ".fq.gz"))
    params:
        adapters = config.get("adapters") or '',
        min_len = config.get("min_read_len", 36),
        max_len_arg = (
            f"--max_length {config.get('max_read_len')}" 
            if config.get("max_read_len") else ''),
        trim_params = config.get("trim_params") or '',
        rrbs = ("--rrbs" if IS_RRBS and not TRIM_NUGEN else ''),
        outdir = os.path.join(OUTPUT_DIR, "02_clean"),
    log:
        os.path.join(OUTPUT_DIR, "logs", "trim_galore.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "trim_galore.{sample}.txt")
    threads: THREADS
    conda: config["conda_env"]
    shell:
        """
        trim_galore --cores $(({threads} - 2)) {params.adapters} \
            --paired --phred33 --gzip -q 20 --stringency 1 -e 0.1 \
            --length {params.min_len} {params.max_len_arg} {params.rrbs} \
            {params.trim_params} --basename {wildcards.sample} \
            -o {params.outdir} {input.fq1} {input.fq2} &> {log}

        mv {params.outdir}/{wildcards.sample}_val_1.fq.gz {output.fq1}
        mv {params.outdir}/{wildcards.sample}_val_2.fq.gz {output.fq2}
        """
