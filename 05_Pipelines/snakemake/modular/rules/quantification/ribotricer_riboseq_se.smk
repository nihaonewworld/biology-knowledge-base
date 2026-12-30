# Used by ngs_24_riboseq_se.
rule ribotricer:
    input:
        candidate_orfs = os.path.join(GENOME, "ribotricer_candidate_ORFs.tsv"),
        bam = BAM
    output:
        bam = temp(os.path.join(OUTPUT_DIR, "06_ribotricer", "{sample}_sorted.bam")),
        qual_txt = os.path.join(OUTPUT_DIR, "06_ribotricer", "{sample}_translating_ORFs.tsv")
    params:
        strand = ("--stranded reverse" if LIB_STRAND == "fr_firststrand"
            else "--stranded yes" if LIB_STRAND == "fr_secondstrand"
            else "--stranded no"),
        prefix = os.path.join(OUTPUT_DIR, "06_ribotricer", "{sample}")
    log:
        os.path.join(OUTPUT_DIR, "logs", "ribotricer.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "ribotricer.{sample}.txt")
    threads: 1
    conda: config["conda_env"]
    shell:
        """
        samtools sort -@ {threads} -o {output.bam} {input.bam}
        samtools index {output.bam}

        ribotricer detect-orfs --bam {output.bam} \
            --ribotricer_index {input.candidate_orfs} \
            --prefix {params.prefix} 1> {log} 2> /dev/null
        """
