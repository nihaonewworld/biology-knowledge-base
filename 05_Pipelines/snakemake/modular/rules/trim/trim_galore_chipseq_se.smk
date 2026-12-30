# Remove adapters and low-quality bases. Processes all libraries.
# Used by ngs_12_chipseq_se.
rule trim_galore:
    input:
        os.path.join(INPUT_DIR, "{lib_id}.fq.gz")
    output:
        temp(os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}.fq.gz"))
    params:
        adapters = config.get("adapters") or '',
        min_len = config.get("min_read_len", 36),
        max_len_arg = (
            f"--max_length {config.get('max_read_len')}" 
            if config.get("max_read_len") else ''),
        trim_params = config.get("trim_params") or '',
        outdir = os.path.join(OUTPUT_DIR, "02_clean")
    log:
        os.path.join(OUTPUT_DIR, "logs", "trim_galore.{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "trim_galore.{lib_id}.txt")
    threads: THREADS
    conda: config["conda_env"]
    shell:
        """
        trim_galore --cores $(({threads} - 2)) {params.adapters} \
            --phred33 --gzip -q 20 --stringency 1 -e 0.1 \
            --length {params.min_len} {params.max_len_arg} \
            {params.trim_params} --basename {wildcards.lib_id} \
            -o {params.outdir} {input} &> {log}

        mv {params.outdir}/{wildcards.lib_id}_trimmed.fq.gz {output}
        """
