# Bulk RNA-seq · Nextflow DSL2

本流程对应 `ngs_21_rnaseq_pe.smk` 和 `ngs_21_rnaseq_se.smk`。一个入口覆盖双端（PE）和单端（SE）文库，保留原流程的工具选择、参考目录约定及主要产物命名。

## 运行

在项目工作目录准备 FASTQ 和项目参数。双端文件命名为 `样本_R1.fq.gz`、`样本_R2.fq.gz`，单端为 `样本.fq.gz`。一个目录对应一种布局，一个样本对应一组 FASTQ。双端缺少任一端时流程会报告样本名并停止。

```bash
pipeline="$HOME/biology-knowledge-base/05_Pipelines/nextflow/rnaseq"
cp "$pipeline/params.example.yaml" rnaseq.yaml
# Edit input_dir, output_dir, genome and library-specific options in rnaseq.yaml.
nextflow run "$pipeline/main.nf" -params-file rnaseq.yaml -resume
```

默认通过 PATH 调用分析工具，可在已有 `ngstools` 环境中运行。Nextflow 需要 24.10 或更高版本。也可保留项目的 Snakemake YAML，在命令行给出 `--layout PE` 或 `--layout SE`。若要由 Nextflow 激活已有 Conda 环境，使用 `-profile conda --conda_env /absolute/path/to/envs/ngstools`。相对路径从启动目录解析。保留该目录的 `.nextflow/` 和 `work/` 可用 `-resume` 续跑。

示例 YAML 对应原 PE 配置示例，启用两种基因计数和两种转录本定量。改为 SE 时，同时检查 `min_read_len`，并将仅适用于双端片段计数的 `count_params: "-B"` 改为 `null`。使用原 SE YAML 时按其设定执行。

## 配置与输出

| 步骤 | 配置 | 主要输出 |
| --- | --- | --- |
| 原始统计、修剪、质控 | Trim Galore、Trimmomatic，或 PE 专用 Cutadapt UMI；FastQC 检查修剪后的 reads | `01_stats/raw_reads.stats.tsv`、`02_clean/*_fastqc.{html,zip}` |
| 去除指定 RNA | `is_rm_rna: true`，通过 `rna_type` 选择 Bowtie2 索引。过滤后 reads 同时供比对和转录本定量 | `02_clean_remove/*.log` |
| 基因组比对 | `align_tool: star` 或 `hisat2`。需要计数或 StringTie 时执行 | `03_align/*.bam`、STAR 最终日志或 HISAT2 summary |
| 基因计数 | `count_tool: [featureCounts, htseq]`，可单选或设为 `[]` | `04_counts/featureCounts.tsv`（按 BAM 文件名排序）、各样本 HTSeq 表 |
| 转录本定量 | `quant_tool: [salmon, kallisto]`，可单选或设为 `[]` | `05_salmon/<样本>/quant.sf`、`05_kallisto/<样本>/abundance.tsv` |
| 转录本组装 | `denovo_tool: stringtie`。逐样本坐标排序和组装，合并所有 GTF，再逐样本重新估计丰度 | `07_stringtie/merge.gtf`、各样本 `.count.gtf` 和 Ballgown 表 |
| 汇总 | MultiQC 汇集当次启用的分支；Nextflow trace 记录各任务资源用量 | `multiqc_report.html`、`multiqc_data/`、`benchmark/trace.tsv` |

参考根目录 `genome` 下需准备所选分支使用的资源：

```text
index/
├── genome.gtf                       # Gene counts and StringTie reference
├── genome_ercc.gtf                  # Gene counts with ercc enabled
├── star_index/ or star_ercc_index/  # STAR genome directory
├── hisat2_index/genome.*            # HISAT2 index prefix
├── bowtie2_index/rrna.*             # Or the prefix named by rna_type
├── salmon_index/                    # Salmon index directory
└── kallisto_index/transcriptome      # Kallisto index file
```

### 参数细节

- `library_strand` 支持 `unstranded`、`fr_firststrand`、`fr_secondstrand`。HISAT2 双端映射为 RF/FR，单端采用 R/F。Salmon 延用原命令的 `-l A --gcBias`；Kallisto 单端沿用片段长度均值 200、标准差 30。
- 未填写 `min_read_len` 时，PE 的 Trim Galore/Trimmomatic 使用 36，SE 分别使用 25、20。Trim Galore 的 `--cores` 至少为 1。Trimmomatic 的 `adapters` 可指定绝对 FASTA 路径。Trim Galore 的同名参数是传给命令行的参数片段。
- PE Cutadapt 保留原流程的两轮修剪及 UMI 截取长度。第一轮去掉读名末尾的传统 `/1`、`/2` 后缀，使两端追加 R1 UMI 后仍可配对。该分支使用自己的长度阈值。原流程仅在注释中列出 fastp，新入口接受已定义的三种修剪实现。
- `rna_type: ncrna` 时，featureCounts 和 HTSeq 均按原流程统计 CDS，其他设置统计 exon。ERCC 开关切换 STAR 索引和计数 GTF；StringTie 仍使用 `genome.gtf`。
- 修剪及过滤产生的中间 FASTQ 位于 `work/`。任务命令、标准输出和错误可按 trace 中的任务哈希在工作目录查看。
