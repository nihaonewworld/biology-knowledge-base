# Quantify expression using featureCounts.
# Used by ngs_22_ripseq_pe.
rule featureCounts:
    input:
        gtf = (os.path.join(GENOME, "index/genome_ercc.gtf") 
            if config.get("ercc", False) 
            else os.path.join(GENOME, "index/genome.gtf")),
        bams = lambda wildcards: [
            get_final_counts_input(
                type('', (), {'lib_id': lib})()) for lib in INPUT_LIB_IDS
        ]
    output:
        os.path.join(OUTPUT_DIR, "08_counts", "featureCounts.tsv")
    params:
        strand = ("-s 2" if LIB_STRAND == "fr_firststrand"
            else "-s 1" if LIB_STRAND == "fr_secondstrand"
            else "-s 0"),
        region = ("exon" if RNA_TYPE != "ncrna" else "CDS"),
        featurecounts_params = config.get("featurecounts_params") or ''
    log:
        os.path.join(OUTPUT_DIR, "logs", "featureCounts.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "featureCounts.txt")
    threads: min(len(INPUT_LIB_IDS), THREADS)
    conda: config["conda_env"]
    shell:
        """
        featureCounts -T {threads} --primary -p --countReadPairs -C \
            {params.featurecounts_params} {params.strand} \
            -g gene_id -t {params.region} --extraAttributes gene_name,gene_type \
            -a {input.gtf} -o {output} {input.bams} &> {log}
        """
