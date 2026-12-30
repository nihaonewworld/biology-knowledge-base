# Convert Bismark COV files to BigWig signal files.
# Used by ngs_11_wgbs.
rule bismark_cov_to_bw:
    input:
        cov = rules.bismark_mergeCpG.output,
        chrom_sizes = os.path.join(GENOME, "index/genome.chrom.sizes")
    output:
        os.path.join(OUTPUT_DIR, "05_bigwig", "{sample}.bw")
    params:
        min_cov = config.get("methylation_filter", {}).get("min_cov", 5),
        max_cov = config.get("methylation_filter", {}).get("max_cov", 99999999)
    threads: 4
    shell:
        """
        zcat {input.cov} | \
        awk -v min_c={params.min_cov} -v max_c={params.max_cov} \
            'BEGIN{{OFS="\\t"}} {{
                depth = $5 + $6; 
                if (depth >= min_c && depth <= max_c) 
                    print $1, $2, $3, $4
            }}' | \
        sort --parallel={threads} -k1,1 -k2,2n | \
        ~/software/ucsc/bedGraphToBigWig stdin {input.chrom_sizes} {output}
        """
