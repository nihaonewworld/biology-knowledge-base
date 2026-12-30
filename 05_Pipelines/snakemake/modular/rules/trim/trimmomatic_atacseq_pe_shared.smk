# Remove adapters and low-quality bases from reads.
# Used by ngs_14_atacseq_pe, ngs_21_rnaseq_pe.
rule trimmomatic:
    input:
        multiext(
            os.path.join(INPUT_DIR, "{sample}"), 
            fq1 = "_R1.fq.gz", fq2 = "_R2.fq.gz")
    output:
        fq1 = temp(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R1.fq.gz")),
        fq2 = temp(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R2.fq.gz")),
        unpaired_R1 = temp(os.path.join(
            OUTPUT_DIR, "02_clean", "{sample}_unpaired_R1.fq.gz")),
        unpaired_R2 = temp(os.path.join(
            OUTPUT_DIR, "02_clean", "{sample}_unpaired_R2.fq.gz"))
    params:
        adapters = config.get("adapters") or os.path.expanduser(
            "~/miniconda3/envs/ngstools/share/trimmomatic/adapters/TruSeq3-PE-2.fa"),
        min_len = config.get("min_read_len", 36),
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
        trimmomatic PE -phred33 -threads {threads} \
            -summary {params.summary} {input.fq1} {input.fq2} \
            {output.fq1} {output.unpaired_R1} \
            {output.fq2} {output.unpaired_R2} \
            ILLUMINACLIP:{params.adapters}:2:30:10:2:True \
            SLIDINGWINDOW:5:20 LEADING:20 TRAILING:20 {params.trim_params} \
            MINLEN:{params.min_len} {params.max_len_arg} &> {log}
        """
