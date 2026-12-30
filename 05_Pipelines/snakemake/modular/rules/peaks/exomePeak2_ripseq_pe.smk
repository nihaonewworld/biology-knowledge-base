# Calls meRIP-seq peaks for each IP-Input pair using exomePeak2.
# Used by ngs_22_ripseq_pe.
rule exomePeak2:
    input:
        ip_bam = os.path.join(
            OUTPUT_DIR, "04_bam", "{sample}_{ip_lib}.bam"),
        input_bam = lambda wildcards: [
            os.path.join(
                OUTPUT_DIR, "04_bam", f"{wildcards.sample}_{ctrl}.bam") 
            for ctrl in SAMPLE_MAP[wildcards.sample]["Input"]
        ],
        gtf = os.path.join(GENOME, "index/genome.gtf")
    output:
        directory(os.path.join(OUTPUT_DIR, "05_exomePeak2", "{sample}_{ip_lib}"))
    params:
        genome = config.get("exomePeak2_genome") or '',
        outdir = os.path.join(OUTPUT_DIR, "05_exomePeak2"),
        prefix = "{sample}_{ip_lib}",
        strandness = ("1st_strand" if LIB_STRAND == "fr_firststrand"
            else "2nd_strand" if LIB_STRAND == "fr_secondstrand"
            else "unstrand"
        ),
        fragment_length = config.get("exomePeak2_fragment_length", 100),
        pvalue = config.get("exomePeak2_pvalue", "1e-05")
    log:
        os.path.join(OUTPUT_DIR, "logs", "exomePeak2.{sample}_{ip_lib}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "exomePeak2.{sample}_{ip_lib}.txt")
    threads: 1
    resources: mem_mb = 16000
    conda: config["conda_r_env"]
    shell:
        """
        Rscript ~/biology_knowledge_base/05_pipelines/scripts/callpeaks_exomePeak2.R \
            --ip {input.ip_bam} --input {input.input_bam} --gtf {input.gtf} \
            --genome {params.genome} --outdir {params.outdir} --prefix {params.prefix} \
            --strandness {params.strandness} --fragment_length {params.fragment_length} \
            --pvalue {params.pvalue} --threads {threads} &> {log}
        """
