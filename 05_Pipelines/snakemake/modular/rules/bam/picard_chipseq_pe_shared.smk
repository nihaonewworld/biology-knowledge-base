# Mark and remove PCR duplicates conditionally via Picard
# Used by ngs_12_chipseq_pe, ngs_12_chipseq_se, ngs_12_cuttag_pe, ngs_22_ripseq_pe.
rule picard:
    input:
        bam = os.path.join(OUTPUT_DIR, "04_bam", ".temp", "{lib_id}.filter.bam")
    output:
        rg_bam = temp(os.path.join(
            OUTPUT_DIR, "04_bam", ".temp", "{lib_id}.bam")),
        bam = os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}.bam"),
        bai = os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}.bam.bai"),
        rmdup = os.path.join(OUTPUT_DIR, "04_bam", "{lib_id}.rmdup.txt")
    params:
        rmdup = "true" if config.get("remove_dups", True) else "false"
    log:
        os.path.join(OUTPUT_DIR, "logs", "picard.{lib_id}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "picard.{lib_id}.txt")
    priority: 50
    threads: 1
    resources:
        mem_mb = 4000,
        tmpdir = os.path.join(OUTPUT_DIR, "04_bam", ".temp")
    conda: config["conda_env"]
    shell:
        """
        picard -Xmx4G AddOrReplaceReadGroups -I {input} -O {output.rg_bam} \
            --RGID 1 --RGLB {wildcards.lib_id} --RGSM {wildcards.lib_id} \
            --RGPL ILLUMINA --RGPU unit --TMP_DIR {resources.tmpdir} 2> {log}

        picard -Xmx4G MarkDuplicates \
            --VALIDATION_STRINGENCY LENIENT --ASSUME_SORT_ORDER coordinate \
            --REMOVE_DUPLICATES {params.rmdup} --TMP_DIR {resources.tmpdir} \
            -I {output.rg_bam} -M {output.rmdup} -O {output.bam} 2>> {log}

        samtools index {output.bam} {output.bai}
        """
