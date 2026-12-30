# Use capture-design metrics for exomes and genome-wide coverage metrics for WGS.
if MODE == "wes":
    rule capture_metrics:
        input:
            bam=FINAL, bai=FINAL + ".bai", ref=REF, aux=REF_AUX,
            targets=TARGETS, baits=str(Path(config["baits"]).expanduser())
        output: METRICS
        log: OUT + "/logs/coverage/{sample}.log"
        shell:
            """
            gatk CollectHsMetrics -I {input.bam:q} -R {input.ref:q} \
                --TARGET_INTERVALS {input.targets:q} --BAIT_INTERVALS {input.baits:q} \
                -O {output:q} > {log:q} 2>&1
            """
else:
    rule genome_metrics:
        input: bam=FINAL, bai=FINAL + ".bai", ref=REF, aux=REF_AUX
        output: METRICS
        log: OUT + "/logs/coverage/{sample}.log"
        shell:
            """
            gatk CollectWgsMetrics -I {input.bam:q} -R {input.ref:q} \
                -O {output:q} > {log:q} 2>&1
            """
