# NuGEN library post-processing, trimming reads.
# Used by ngs_11_wgbs.
rule NuMetRRBS:
    input:
        fq1 = rules.trim_galore.output.fq1,
        fq2 = rules.trim_galore.output.fq2
    output:
        fq1 = temp(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R1.fq.gz")),
        fq2 = temp(os.path.join(OUTPUT_DIR, "02_clean", "{sample}_R2.fq.gz"))
    params:
        outdir = os.path.join(OUTPUT_DIR, "02_clean")
    log:
        os.path.join(OUTPUT_DIR, "logs", "NuMetRRBS.{sample}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "NuMetRRBS.{sample}.txt")
    conda:
        config["conda_py2"]
    shell:
        """
        python ~/software/NuGen/NuMetRRBS/trimRRBSdiversityAdaptCustomers.py \
            -1 {input.fq1} -2 {input.fq2} &> {log}

        mv {params.outdir}/{wildcards.sample}_R1_trimmed.fq_trimmed.fq.gz {output.fq1}
        mv {params.outdir}/{wildcards.sample}_R2_trimmed.fq_trimmed.fq.gz {output.fq2}
        """
