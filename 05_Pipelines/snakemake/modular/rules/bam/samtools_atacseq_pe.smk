# Filter by mapQ, remove mitochondrial reads, and sort BAM files.
# Used by ngs_14_atacseq_pe.
rule samtools:
    input:
        BAM
    output:
        bam = temp(os.path.join(OUTPUT_DIR, "04_bam", ".temp", "{sample}.filter.bam"))
    params:
        filter_expr = lambda wildcards: (
            '' if not config.get("filter_chrm") 
            else " -e 'rname != \"chrM\"'" if config.get("filter_chrm") is True 
            else f" -e 'rname != \"{config.get('filter_chrm')}\"'")
    log:
        os.path.join(OUTPUT_DIR, "logs", "samtools.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "samtools.{sample}.txt")
    priority: 50
    threads: 5
    resources:
        tmpdir = os.path.join(OUTPUT_DIR, "04_bam", ".temp")
    conda: config["conda_env"]
    shell:
        """
        samtools view -q 30 -f 2 -F 1804 -u {params.filter_expr} {input} 2> {log} | \
            samtools sort -@ 4 -o {output.bam} 2>> {log}
        """
