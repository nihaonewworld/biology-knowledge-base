# Quantify expression using HTseq.
# Used by scs_01_smartseq2.
rule htseq_count:
    input:
        gtf = (os.path.join(GENOME, "index/genome_ercc.gtf") 
            if config.get("ercc", False) 
            else os.path.join(GENOME, "index/genome.gtf")),
        bam = BAM
    output:
        os.path.join(OUTPUT_DIR, "04_counts", "{sample}.tsv")
    params:
        strand = ("-s reverse" if LIB_STRAND == "fr_firststrand"
            else "-s yes" if LIB_STRAND == "fr_secondstrand"
            else "-s no")
    log:
        os.path.join(OUTPUT_DIR, "logs", "htseq.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "htseq.{sample}.txt")
    threads: 1
    conda: config["conda_env"]
    shell:
        """
        htseq-count -f bam -r name -a 10 -m union --nonunique none \
            -t exon -i gene_id {params.strand} \
            --additional-attr=gene_name --additional-attr=gene_type \
            --secondary-alignments=ignore --supplementary-alignments=ignore \
            -c {output} {input.bam} {input.gtf} &> {log}
        """
