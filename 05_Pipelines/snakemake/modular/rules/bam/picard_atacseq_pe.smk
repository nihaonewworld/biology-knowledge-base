# Mark and remove PCR duplicates conditionally via Picard
# Used by ngs_14_atacseq_pe.
rule picard:
    input:
        bam = os.path.join(OUTPUT_DIR, "04_bam", ".temp", "{sample}.filter.bam")
    output:
        rg_bam = temp(os.path.join(OUTPUT_DIR, "04_bam", ".temp", "{sample}.bam")),
        bam = os.path.join(OUTPUT_DIR, "04_bam", "{sample}.bam"),
        bai = os.path.join(OUTPUT_DIR, "04_bam", "{sample}.bam.bai"),
        rmdup = os.path.join(OUTPUT_DIR, "04_bam", "{sample}.rmdup.txt")
    params:
        rmdup = "true" if config.get("remove_dups", True) else "false"
    log:
        os.path.join(OUTPUT_DIR, "logs", "picard.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "picard.{sample}.txt")
    priority: 50
    threads: 1
    resources:
        mem_mb = 4000,
        tmpdir = os.path.join(OUTPUT_DIR, "04_bam", ".temp")
    conda: config["conda_env"]
    shell:
        """
        picard -Xmx4G AddOrReplaceReadGroups -I {input} -O {output.rg_bam} \
            --RGID 1 --RGLB {wildcards.sample} --RGSM {wildcards.sample} \
            --RGPL ILLUMINA --RGPU unit --TMP_DIR {resources.tmpdir} 2> {log}

        picard -Xmx4G MarkDuplicates \
            --VALIDATION_STRINGENCY LENIENT --ASSUME_SORT_ORDER coordinate \
            --REMOVE_DUPLICATES {params.rmdup} --TMP_DIR {resources.tmpdir} \
            -I {output.rg_bam} -M {output.rmdup} -O {output.bam} 2>> {log}

        samtools index {output.bam} {output.bai}
        """
