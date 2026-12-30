# Mask known polymorphic sites when fitting the sequencing error model.
TABLE = OUT + "/bqsr/{sample}.recal.table"


rule base_recalibrator:
    input:
        bam=MARKED, bai=MARKED + ".bai", ref=REF, aux=REF_AUX,
        sites=KNOWN, indexes=[site + ".tbi" for site in KNOWN],
        intervals=[TARGETS] if MODE == "wes" else []
    output: TABLE
    params:
        known=join([arg for site in KNOWN for arg in ("--known-sites", site)]),
        region=join(["-L", TARGETS]) if MODE == "wes" else ""
    log: OUT + "/logs/base_recalibrator/{sample}.log"
    shell:
        """
        gatk BaseRecalibrator -R {input.ref:q} -I {input.bam:q} {params.known} \
            {params.region} -O {output:q} > {log:q} 2>&1
        """


rule apply_bqsr:
    # Recalibrate the complete BAM, including off-target reads from capture libraries.
    input: bam=MARKED, bai=MARKED + ".bai", table=TABLE, ref=REF, aux=REF_AUX
    output: FINAL
    log: OUT + "/logs/apply_bqsr/{sample}.log"
    shell:
        """
        gatk ApplyBQSR -R {input.ref:q} -I {input.bam:q} --bqsr-recal-file {input.table:q} \
            --create-output-bam-index false -O {output:q} > {log:q} 2>&1
        """


rule index_final:
    input: FINAL
    output: FINAL + ".bai"
    shell: "samtools index {input:q} {output:q}"
