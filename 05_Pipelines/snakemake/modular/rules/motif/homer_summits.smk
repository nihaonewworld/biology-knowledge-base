# Analyze the top 3,000 non-blacklisted MACS summits.
# The workflow supplies its sample wildcard pattern and rules.macs.output.summits.
rule homer:
    input:
        bed = rules.macs.output.summits,
        genome = os.path.join(GENOME, "index/genome.fa"),
        blacklist = os.path.expanduser(config.get("blacklist")),
        motifs = os.path.expanduser(config.get("motifs"))
    output:
        temp1 = temp(os.path.join(OUTPUT_DIR, "06_motif", MOTIF_SAMPLE_PATTERN + ".temp1.bed")),
        temp2 = temp(os.path.join(OUTPUT_DIR, "06_motif", MOTIF_SAMPLE_PATTERN + ".temp2.bed")),
        outdir = directory(os.path.join(OUTPUT_DIR, "06_motif", MOTIF_SAMPLE_PATTERN))
    log:
        os.path.join(OUTPUT_DIR, "logs", f"homer.{MOTIF_SAMPLE_PATTERN}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", f"homer.{MOTIF_SAMPLE_PATTERN}.txt")
    threads: 4
    conda: config["conda_env"]
    shell:
        """
        bedtools intersect -v -a {input.bed} -b {input.blacklist} \
            > {output.temp1} 2> {log}

        sort -k5,5nr {output.temp1} | sed -n '1,3000p' > {output.temp2}

        findMotifsGenome.pl {output.temp2} {input.genome} {output.outdir} \
            -p {threads} -mask -size 50 -len 6,8,10,12 -S 25 \
            -mknown {input.motifs} &>> {log}
        """
