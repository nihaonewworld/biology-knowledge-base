# Remove adapters, low-quality bases and extract UMI from reads.
# Used by ngs_21_rnaseq_pe.
rule cutadapt:
    input:
        multiext(
            os.path.join(INPUT_DIR, "{sample}"), 
            fq1 = "_R1.fq.gz", fq2 = "_R2.fq.gz")
    output:
        fq1 = temp(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R1.fq.gz")),
        fq2 = temp(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R2.fq.gz"))
    params:
        trim_R1 = os.path.join(
            OUTPUT_DIR, "02_clean", "{sample}_trim_R1.fq.gz"),
        trim_R2 = os.path.join(
            OUTPUT_DIR, "02_clean", "{sample}_trim_R2.fq.gz"),
        adapters = config.get("adapters") or '',
        min_len = config.get("min_read_len", 36),
        outdir = os.path.join(OUTPUT_DIR, "02_clean")
    log:
        os.path.join(OUTPUT_DIR, "logs", "cutadapt.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "cutadapt.{sample}.txt")
    threads: THREADS
    conda: config["conda_env"]
    shell:
        """
        # Trim adapters
        cutadapt -j {threads} -q 20 --trim-n -m 25 -M 150 \
            -a AGATCGGAAGAGCACACGTCTGAACTCCAG \
            -A AGATCGGAAGAGCGTCGTGTAGGGAAAGAG \
            -o {params.trim_R1} -p {params.trim_R2} \
            {input.fq1} {input.fq2} > {log} 2>&1
        # -a CTGTCTCTTATACACATCT -A CTGTCTCTTATACACATCT \

        # Extracting the umi sequence
        cutadapt -j {threads} -q 20 -m 20 --action=trim \
            -u 8 -u -4 -U -8 -U 4 \
            --rename='{{id}}_{{r1.cut_prefix}} {{comment}}' \
            -o {output.clean_R1} -p {output.clean_R2} \
            {params.trim_R1} {params.trim_R2} >> {log} 2>&1
        """
