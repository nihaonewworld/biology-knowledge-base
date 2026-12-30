# Remove adapters and low-quality bases from reads.
# Used by ngs_12_chipseq_pe, ngs_22_ripseq_pe.
rule trimmomatic:
    input:
        fq1 = os.path.join(INPUT_DIR, "{lib_id}_R1.fq.gz"),
        fq2 = os.path.join(INPUT_DIR, "{lib_id}_R2.fq.gz")
    output:
        fq1 = temp(os.path.join(
            OUTPUT_DIR, "02_clean", "{lib_id}_R1.fq.gz")),
        fq2 = temp(os.path.join(
            OUTPUT_DIR, "02_clean", "{lib_id}_R2.fq.gz")),
        unpaired_R1 = temp(os.path.join(
            OUTPUT_DIR, "02_clean", "{lib_id}_unpaired_R1.fq.gz")),
        unpaired_R2 = temp(os.path.join(
            OUTPUT_DIR, "02_clean", "{lib_id}_unpaired_R2.fq.gz"))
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
        trimmomatic PE -phred33 -threads {threads} \
            -summary {params.summary} {input.fq1} {input.fq2} \
            {output.fq1} {output.unpaired_R1} \
            {output.fq2} {output.unpaired_R2} \
            ILLUMINACLIP:{params.adapters}:2:30:10:2:True \
            SLIDINGWINDOW:5:20 LEADING:20 TRAILING:20 {params.trim_params} \
            MINLEN:{params.min_len} {params.max_len_arg} &> {log}
        """
