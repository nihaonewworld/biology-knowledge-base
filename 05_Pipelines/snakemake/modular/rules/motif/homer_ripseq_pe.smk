# Perform motif enrichment analysis on peak summits using Homer.
# Used by ngs_22_ripseq_pe.
rule homer:
    input:
        bed = rules.macs.output.summits,
        genome = os.path.join(GENOME, "index/genome.fa")
    output:
        directory(os.path.join(OUTPUT_DIR, "06_motif", "{sample}_{ip_lib}"))
    log:
        os.path.join(OUTPUT_DIR, "logs", "homer.{sample}_{ip_lib}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "homer.{sample}_{ip_lib}.txt")
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        findMotifsGenome.pl {input.bed} {input.genome} {output} \
            -p {threads} -rna -basic -size 200 -len 5,6,7,8 -S 25 -fdr &> {log}
        """
