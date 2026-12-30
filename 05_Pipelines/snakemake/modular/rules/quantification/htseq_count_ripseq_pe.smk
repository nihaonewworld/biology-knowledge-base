# Quantify expression using HTseq.
# Used by ngs_22_ripseq_pe.
rule htseq_count:
    input:
        gtf = (os.path.join(GENOME, "index/genome_ercc.gtf") 
            if config.get("ercc", False) 
            else os.path.join(GENOME, "index/genome.gtf")),
        bam = get_final_counts_input
    output:
        os.path.join(OUTPUT_DIR, "08_counts", "{lib_id}.tsv")
    params:
        strand = ("-s reverse" if LIB_STRAND == "fr_firststrand"
            else "-s yes" if LIB_STRAND == "fr_secondstrand"
            else "-s no"),
        region = ("exon" if RNA_TYPE != "ncrna" else "CDS")
    log:
        os.path.join(OUTPUT_DIR, "logs", "htseq.{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "htseq.{lib_id}.txt")
    threads: 1
    conda: config["conda_env"]
    shell:
        """
        htseq-count -f bam -r name -a 10 -m union --nonunique none \
            -t {params.region} -i gene_id {params.strand} \
            --additional-attr=gene_name --additional-attr=gene_type \
            --secondary-alignments=ignore --supplementary-alignments=ignore \
            -c {output} {input.bam} {input.gtf} &> {log}
        """
