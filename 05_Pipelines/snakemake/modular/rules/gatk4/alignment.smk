# Coordinate-sort each read group independently before sample-level duplicate marking.
UNIT_BAM = OUT + "/work/units/{unit}.bam"
MARKED = OUT + "/work/{sample}.marked.bam"


def read_group(wc):
    row = UNITS[wc.unit]
    return r"@RG\tID:{unit}\tSM:{sample}\tLB:{library}\tPL:ILLUMINA\tPU:{unit}".format(**row)


rule align_unit:
    input:
        ref=REF,
        index=[REF + ext for ext in (".amb", ".ann", ".bwt", ".pac", ".sa")],
        r1=lambda wc: UNITS[wc.unit]["r1"],
        r2=lambda wc: UNITS[wc.unit]["r2"]
    output:
        temp(UNIT_BAM)
    params:
        rg=read_group,
        bwa_threads=lambda wc, threads: max(1, threads - 1)
    threads: config.get("threads", 6)
    log: OUT + "/logs/align/{unit}.log"
    shell:
        """
        (bwa mem -M -t {params.bwa_threads} -R {params.rg:q} \
            {input.ref:q} {input.r1:q} {input.r2:q} | \
            samtools sort -o {output:q} -) 2> {log:q}
        """


rule mark_duplicates:
    input:
        lambda wc: expand(UNIT_BAM, unit=BY_SAMPLE[wc.sample])
    output:
        bam=temp(MARKED),
        metrics=OUT + "/qc/{sample}.duplicates.txt"
    params:
        inputs=lambda wc, input: join([arg for bam in input for arg in ("-I", bam)])
    log: OUT + "/logs/duplicates/{sample}.log"
    resources: mem_mb=config.get("markdup_mem_mb", 6144)
    shell:
        """
        gatk --java-options "-Xmx$(({resources.mem_mb} * 3 / 4))m" MarkDuplicates \
            {params.inputs} -O {output.bam:q} -M {output.metrics:q} > {log:q} 2>&1
        """


rule index_marked:
    input: MARKED
    output: temp(MARKED + ".bai")
    shell: "samtools index {input:q} {output:q}"
