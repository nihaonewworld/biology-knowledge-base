# 可复用的 Snakemake NGS 规则

`workflows/` 中的 10 个入口与上一级同名流程一一对应。入口负责读取配置、识别样本、匹配对照和定义最终目标。`rules/` 按分析步骤存放英文注释的规则。WGS 原入口为空，历史归档位于原目录的 `legacy_2024/`。

## 使用已有配置

在存放原项目 `config.yaml` 的工作目录运行。入口文件开头保留了对应的配置示例。以下以双端 ChIP-seq 为例，先检查任务图，再按原项目的环境设置执行。

```bash
workflow_dir="$HOME/biology-knowledge-base/05_Pipelines/snakemake/modular/workflows"
snakemake -s "$workflow_dir/ngs_12_chipseq_pe.smk" --cores 8 --dry-run --printshellcmds
```

## 在新流程中调用规则

Snakemake 的 `include` 路径相对于当前 Snakefile。规则读取入口定义的变量。选模块时要核对读段布局、通配符、上游文件名和下游所需的命名输出。每个入口都展示了完整的加载顺序。同名工具有多个实现时，在一个入口的同一配置分支中只加载一个。

| 步骤 | 目录 | 复用时需核对 |
| --- | --- | --- |
| 读段修剪 | `rules/trim/` | PE/SE、接头、最短读长、输出文件名 |
| 比对和 rRNA 去除 | `rules/align/` | 索引、读段来源、临时 BAM 的保留方式 |
| BAM 处理、质控和信号 | `rules/bam/`、`rules/qc/`、`rules/signal/` | 链特异性、过滤、归一化和样本集合 |
| Peak calling | `rules/peaks/` | BAM 格式、对照匹配、是否分链、峰文件类型 |
| Motif 富集 | `rules/motif/` | summit 或 RIP-seq 的输入、blacklist 和 motif 数据库 |
| 定量和甲基化 | `rules/quantification/`、`rules/methylation/` | 注释、计数输入、甲基化上下文 |

例如，在 `workflows/` 下的新双端入口中，定义 `INPUT_DIR`、`OUTPUT_DIR`、`THREADS`，导入 `os` 并加载含 `conda_env` 的配置后，可直接引用 ChIP-seq 和 RIP-seq 共用的修剪规则。它从输入目录读取 `{lib_id}_R1.fq.gz` 和 `{lib_id}_R2.fq.gz`，在输出目录的 `02_clean/` 下生成同名文件。

```python
include: "../rules/trim/trim_galore_chipseq_pe_shared.smk"
```

对于 HOMER，先加载提供 `rules.macs.output.summits` 的规则，再指定输出文件使用的样本通配符。下面是 ATAC-seq 的写法。该规则还需要 `GENOME`、`OUTPUT_DIR` 及配置中的 `blacklist`、`motifs` 和 `conda_env`。

```python
MOTIF_SAMPLE_PATTERN = "{sample}"
include: "../rules/motif/homer_summits.smk"
```

ChIP-seq 的两个入口共用 `rules/peaks/macs_chipseq.smk`。入口分别传入 `BAMPE` 或 `BAM`、IP 样本通配符和对照 BAM 查询函数。ATAC-seq、CUT&Tag 和 RIP-seq 的 peak calling 保留各自的参数和对照逻辑。

## 原流程中值得确认的设置

- 双端 ChIP-seq 示例写的是 `callpeak_tool: [macs2]`，实际命令为 `macs3 callpeak`。请确认该配置值是否作为历史别名保留。
- 同一入口接受 `resg`，但对应分支只有 `pass`。单独选择它不会添加 peak 或 motif 目标。
- 多个 Trim Galore 规则传入 `--cores $(({threads} - 2))`。调度分配到两个或更少线程时，该表达式会得到零或负值。使用较小的 `--cores` 时，可先通过 dry-run 核对实际命令。

## GATK4 双端 WGS / WES

[WGS/WES 共用入口](workflows/ngs_02_wgs_wes.smk) 从每个测序单元的双端 FASTQ 开始。BWA-MEM 使用仓库重测序笔记中的 `-M` 和 read group，比对结果按坐标排序。同一样本的所有测序单元一起进入 GATK MarkDuplicates，按文库标记重复并输出指标。BaseRecalibrator 使用配置的 known-sites 建模，ApplyBQSR 输出完整的样本级 BAM。这里选择笔记中的“标记并保留重复读段”方案，保留线粒体、非 proper pair 和低 MAPQ 记录供下游工具按用途筛选。

1. 将 [config.yaml](examples/gatk4/config.yaml) 和 [samples.tsv](examples/gatk4/samples.tsv) 复制到项目工作目录。每行填写一个测序单元的 R1/R2，`unit` 在表内唯一；同一样本跨 lane 复用 `sample`，同一物理文库跨 lane 复用 `library`。可填写已完成接头修剪的 FASTQ。相对路径以运行目录为基准。
2. 提供未压缩的参考 FASTA、同路径 BWA 索引、FASTA 的 `.fai` 和同名 `.dict`。每个 known-sites VCF 使用 bgzip 压缩并配有 `.tbi`。参考、已知位点和捕获设计须使用同一组装及 contig 命名。缺少的参考索引可用 `bwa index ref/genome.fa`、`samtools faidx ref/genome.fa` 和 `gatk CreateSequenceDictionary -R ref/genome.fa` 生成。已知位点用于避免把真实多态性计入测序误差。[GATK BaseRecalibrator 文档](https://gatk.broadinstitute.org/hc/en-us/articles/360037426811-BaseRecalibrator)
3. WGS 使用 `assay: wgs`，输出 CollectWgsMetrics。WES 使用 `assay: wes`，填写实际捕获试剂的 `baits` 和 `targets`，输出 CollectHsMetrics。如果厂商提供 BED，可分别用 `gatk BedToIntervalList -I design.bed -O design.interval_list -SD ref/genome.dict` 转换。WES 在 targets 内建模 BQSR，可选的变异检测也限定在 targets 内。默认无区间扩展，ApplyBQSR 仍处理全 BAM。
4. 在 PATH 能找到 Snakemake ≥9.6、BWA、SAMtools 和 GATK4 的环境中，从项目工作目录运行。先检查任务图，再提交实际任务。

```bash
workflow="$HOME/biology-knowledge-base/05_Pipelines/snakemake/modular/workflows/ngs_02_wgs_wes.smk"
snakemake -s "$workflow" --cores 8 --dry-run --printshellcmds
snakemake -s "$workflow" --cores 8
```

主要产物在 `output_dir` 下：`bam/*.bqsr.bam` 及其索引、`bqsr/*.recal.table`、`qc/*.duplicates.txt` 和 `qc/*.wgs.metrics.txt` 或 `qc/*.wes.metrics.txt`。单元 BAM 和标记重复后的中间 BAM 完成依赖任务后由 Snakemake 清理。

`emit_gvcf: true` 可额外生成 HaplotypeCaller 的单样本 `gvcf/*.g.vcf.gz` 和索引，供后续联合分型。此开关采用 GATK 的默认二倍体模型，适用于胚系分析。体细胞分析可直接使用默认输出的 BQSR BAM。
