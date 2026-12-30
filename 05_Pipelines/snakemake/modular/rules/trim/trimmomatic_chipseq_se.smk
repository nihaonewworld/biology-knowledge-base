# Remove adapters and low-quality bases from reads.
# Used by ngs_12_chipseq_se.
rule trimmomatic:
    input:
        os.path.join(INPUT_DIR, "{lib_id}.fq.gz")
    output:
        temp(os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}.fq.gz"))
    params:
        adapters = config.get("adapters") or os.path.expanduser(
            "~/miniconda3/envs/ngstools/share/trimmomatic/adapters/TruSeq3-PE-2.fa"),
        min_len = config.get("min_read_len", 36),
        max_len_arg = (
            f"CROP:{config.get('max_read_len')}" 
            if config.get("max_read_len") else ''),
        trim_params = config.get("trim_params") or '',
        summary = os.path.join(OUTPUT_DIR, "02_clean", "{lib_id}.summary")
    log:
        os.path.join(OUTPUT_DIR, "logs", "trimmomatic.{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "trimmomatic.{lib_id}.txt")
    threads: THREADS
    conda: config["conda_env"]
    shell:
        """
        trimmomatic SE -phred33 -threads {threads} \
            -summary {params.summary} {input} {output} \
            ILLUMINACLIP:{params.adapters}:2:30:10 \
            SLIDINGWINDOW:5:20 LEADING:20 TRAILING:20 {params.trim_params} \
            MINLEN:{params.min_len} {params.max_len_arg} &> {log}
        """
