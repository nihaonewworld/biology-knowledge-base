# Optional diploid germline endpoint; retain the index for joint genotyping.
rule haplotypecaller:
    input:
        bam=FINAL, bai=FINAL + ".bai", ref=REF, aux=REF_AUX,
        intervals=[TARGETS] if MODE == "wes" else []
    output: gvcf=GVCF, index=GVCF + ".tbi"
    params: region=join(["-L", TARGETS]) if MODE == "wes" else ""
    log: OUT + "/logs/haplotypecaller/{sample}.log"
    shell:
        """
        gatk HaplotypeCaller -R {input.ref:q} -I {input.bam:q} -ERC GVCF \
            {params.region} -O {output.gvcf:q} > {log:q} 2>&1
        """
