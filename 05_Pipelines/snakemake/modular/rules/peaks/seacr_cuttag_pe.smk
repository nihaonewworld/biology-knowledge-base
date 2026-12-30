# Sparse Enrichment Analysis for CUT&RUN.
# Used by ngs_12_cuttag_pe.
rule seacr:
    input:
        bam = os.path.join(OUTPUT_DIR, "04_bam", "{sample}_{ip_lib}.bam"),
        chrom_sizes = os.path.join(GENOME, "index/genome.chrom.sizes")
    output:
        bdg = os.path.join(OUTPUT_DIR, "05_seacr", "{sample}_{ip_lib}.bdg"),
        bed = os.path.join(OUTPUT_DIR, "05_seacr", "{sample}_{ip_lib}.stringent.bed")
    params:
        seacr = "~/software/ngsToolkit/SEACR/SEACR_1.3.sh",
        prefix = os.path.join(OUTPUT_DIR, "05_seacr", "{sample}_{ip_lib}")
    log:
        os.path.join(OUTPUT_DIR, "logs", "seacr.{sample}_{ip_lib}.log")
    benchmark:
        os.path.join(OUTPUT_DIR, "benchmark", "seacr.{sample}_{ip_lib}.txt")
    threads: 4
    resources:
        mem_mb = 4000
    conda: config["conda_env"]
    shell:
        """
        samtools sort -@ {threads} -n -u {input.bam} | \
            bedtools bamtobed -bedpe -i - | \
            awk 'BEGIN{{OFS="\t"}} $1==$4 && $6-$2 < 1000 {{print $1, $2, $6}}' | \
            sort -k1,1 -k2,2n -k3,3n | \
            bedtools genomecov -bg -i stdin -g {input.chrom_sizes} \
                > {output.bdg}

        bash {params.seacr} {output.bdg} 0.05 norm stringent \
            {params.prefix} &> {log}
        """
