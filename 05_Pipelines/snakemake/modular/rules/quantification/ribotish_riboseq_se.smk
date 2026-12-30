# Quantify expression using HTseq.
# Used by ngs_24_riboseq_se.
rule ribotish:
    input:
        fa = os.path.join(GENOME, "index/genome.fa"),
        gtf = os.path.join(GENOME, "index/genome.gtf"),
        bam = BAM
    output:
        bam = temp(os.path.join(OUTPUT_DIR, "06_ribotish", "{sample}_sorted.bam")),
        qual_txt = os.path.join(OUTPUT_DIR, "06_ribotish", "{sample}_qual.txt"),
        qual_pdf = os.path.join(OUTPUT_DIR, "06_ribotish", "{sample}_qual.pdf"),
        para_py = os.path.join(OUTPUT_DIR, "06_ribotish", "{sample}_para.py"),
        pred = os.path.join(OUTPUT_DIR, "06_ribotish", "{sample}.pred.longest.txt")
    params:
    log:
        os.path.join(OUTPUT_DIR, "logs", "ribotish.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "ribotish.{sample}.txt")
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        samtools sort -@ {threads} -o {output.bam} {input.bam}
        samtools index {output.bam}

        ribotish quality -p {threads} -l 25,35 -g {input.gtf} -b {output.bam} \
            -o {output.qual_txt} -f {output.qual_pdf} -r {output.para_py} &> {log}

        ribotish predict -p {threads} --longest --seq --inframecount \
            -g {input.gtf} -f {input.fa} --ribopara {output.para_py} \
            -b {output.bam} -o {output.pred} &>> {log}
        """
