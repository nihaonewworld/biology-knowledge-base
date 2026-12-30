# Used by ngs_21_rnaseq_pe, ngs_21_rnaseq_se.
rule stringtie_merge:
    input:
        expand(
            os.path.join(
                OUTPUT_DIR, "07_stringtie", "{sample}.gtf"
                ), sample=SAMPLES)
    output:
        os.path.join(OUTPUT_DIR, "07_stringtie", "merge.gtf")
    params:
        gtf = os.path.join(GENOME, "index/genome.gtf"),
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "stringtie_merge.txt")
    conda: config["conda_env"]
    shell:
        """
        stringtie --merge -G {params.gtf} -o {output} {input}
        """
