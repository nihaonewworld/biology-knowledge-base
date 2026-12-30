# Remove adapters and low-quality bases from reads.
# Used by ngs_21_rnaseq_se, ngs_24_riboseq_se, scs_01_smartseq2.
rule trimmomatic:
    input:
        os.path.join(INPUT_DIR, "{sample}.fq.gz")
    output:
        temp(os.path.join(OUTPUT_DIR, "02_clean", "{sample}.fq.gz"))
    params:
        adapters = config.get("adapters") or os.path.expanduser(
            "~/miniconda3/envs/ngstools/share/trimmomatic/adapters/TruSeq3-PE-2.fa"),
        min_len = config.get("min_read_len", "20"),
        max_len_arg = (
            f"CROP:{config.get('max_read_len')}" 
            if config.get("max_read_len") else ''),
        trim_params = config.get("trim_params") or '',
        summary = os.path.join(OUTPUT_DIR, "02_clean", "{sample}.summary")
    log:
        os.path.join(OUTPUT_DIR, "logs", "trimmomatic.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "trimmomatic.{sample}.txt")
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
