---
Title: Single-cell Omics Technologies
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2020-06-08
Modified: 2026-12-12
ai-usage: Original draft by author; text revised and expanded with the assistance of AI.
---
# 1. Introduction

Single-cell sequencing assigns DNA or RNA sequences to individual cells so that molecular variation can be studied within a tissue or population. In a tissue containing several cell types, an increase in bulk RNA abundance can reflect more cells of one type, increased expression within that type, or both. Resolving individual cells makes these explanations distinguishable, provided that the preparation adequately samples the populations of interest. The first mammalian single-cell mRNA-seq experiments demonstrated transcript discovery in an individual cell. Later methods used molecular barcodes to measure the composition of entire tissues and to detect transcriptional states within cell types. [Kolodziejczyk et al. (2015)](https://doi.org/10.1016/j.molcel.2015.04.005), [Tang et al. (2009)](https://doi.org/10.1038/nmeth.1315), [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002), [Han et al. (2018)](https://doi.org/10.1016/j.cell.2018.02.001).

The unit of observation can also be an isolated nucleus. Its chromatin and nuclear RNA are accessible even in some frozen specimens, but the loss of cytoplasmic RNA changes the transcripts recovered. The choice of assay then defines the molecular observation. An RNA library records sampled transcripts, an accessibility library records transposase insertions, and a methylome library records the modification state of covered cytosines. A cell can therefore be well characterized by one assay and sparsely covered by another. [Macaulay et al. (2017)](https://doi.org/10.1016/j.tig.2016.12.003), [Habib et al. (2017)](https://doi.org/10.1038/nmeth.4407), [Buenrostro et al. (2015)](https://doi.org/10.1038/nature14590), [Smallwood et al. (2014)](https://doi.org/10.1038/nmeth.3035), [Mimitou et al. (2021)](https://doi.org/10.1038/s41587-021-00927-2).

## 1.1 Cell isolation and indexing

**Isolation** separates cells or nuclei from tissue and, in some workflows, from one another. **Indexing** records the origin of molecules before pooling. A **cell barcode (CB)** identifies a partition or a combination of labeling steps. A **unique molecular identifier (UMI)** labels a molecule before amplification. In a gene-counting assay, reads with the same corrected cell barcode, gene assignment and UMI usually represent one captured molecule. This estimate depends on capture efficiency, UMI collisions and sequencing errors. A **sample tag** identifies a specimen, whereas a **library index** identifies a sequencing library. One library may contain thousands of cells from many specimens. [Islam et al. (2014)](https://doi.org/10.1038/nmeth.2772), [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049), [Rosenberg et al. (2018)](https://doi.org/10.1126/science.aam8999), [Mimitou et al. (2019)](https://doi.org/10.1038/s41592-019-0392-0).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/umi-islam.jpg" alt="Distinct molecular labels distinguish original templates from amplification products." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 1.</strong> Molecular counting. Several reads can descend from one tagged template. Counting distinct UMIs reduces the effect of unequal amplification. <a href="https://www.nature.com/articles/nmeth.2772/figures/1">Islam et al. (2014), Fig. 1</a>.
    </figcaption>
</figure>

**Cell calling** identifies barcodes whose molecular profiles are consistent with a cell or nucleus. Two cells in one droplet can yield a single apparent profile, and RNA released from damaged cells can produce signal in otherwise empty droplets. Split–pool methods have an analogous failure mode when two cells receive the same complete barcode combination. These distinctions matter when estimating a population frequency or interpreting two lineage markers in one profile. [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002), [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049), [Rosenberg et al. (2018)](https://doi.org/10.1126/science.aam8999).

**Sample multiplexing.** Consider a donor whose cells are split between treatment and control. The genotype-based method demuxlet can assign pooled cells to donors using expressed genetic variants, but both aliquots share a genotype. [Kang et al. (2018)](https://doi.org/10.1038/nbt.4042).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/demuxlet.jpg" alt="Donor genotypes are compared with variants observed in droplet RNA sequencing reads." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 2.</strong> Genotype-based demultiplexing. Panel a shows how demuxlet uses naturally occurring variants to assign barcodes to donors and flag mixtures of two donors. <a href="https://www.nature.com/articles/nbt.4042/figures/1">Kang et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

**Cell Hashing** uses a distinct oligonucleotide tag for each specimen. Antibodies deliver the tag to cell-surface proteins. Labeling each aliquot separately preserves treatment identity. A barcode with strong signals from two tags suggests a cross-sample multiplet. A doublet from one aliquot can escape detection by either method. [Kang et al. (2018)](https://doi.org/10.1038/nbt.4042), [Stoeckius et al. (2018)](https://doi.org/10.1186/s13059-018-1603-1).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/cell-hashing.png" alt="Antibodies label specimens separately before pooling and droplet capture." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 3.</strong> Cell Hashing. Sample-specific antibody tags and transcript counts share the droplet barcode. Panel a shows how labeling before pooling retains specimen identity. <a href="https://link.springer.com/article/10.1186/s13059-018-1603-1/figures/1">Stoeckius et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

| Strategy | How cellular identity is retained | Strengths | Limitations | Representative methods |
| --- | --- | --- | --- | --- |
| Micromanipulation or fluorescence-activated cell sorting (FACS) into plates | One cell per well with a library index or early cell barcode | Flexible chemistry and recovery of selected cells. Index sorting can retain each cell’s fluorescence measurements | Separate reactions increase handling and reagent use | Tang's method, Smart-seq2/3, CEL-Seq2 [Tang et al. (2009)](https://doi.org/10.1038/nmeth.1315), [Picelli et al. (2014)](https://doi.org/10.1038/nprot.2014.006), [Hashimshony et al. (2016)](https://doi.org/10.1186/s13059-016-0938-8). |
| Valve-based microfluidics | Individual cells occupy separate reaction chambers | Integrated capture and reaction handling in small volumes | Device geometry limits the range of cell sizes and requires dedicated hardware | C1 implementations of single-cell RNA-seq [Hashimshony et al. (2016)](https://doi.org/10.1186/s13059-016-0938-8). |
| Droplet microfluidics | Cells and barcoded beads are co-encapsulated in water-in-oil droplets | Thousands of cells can be processed in parallel | Multiplets, empty droplets, ambient RNA, and loading losses | Drop-seq, inDrop, 10x droplet gene expression [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002), [Klein et al. (2015)](https://doi.org/10.1016/j.cell.2015.04.044), [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049). |
| Particle-templated emulsification | Mixing with oil forms droplets around barcoded hydrogel particles | Parallel partitioning without a microfluidic controller | Cells still load stochastically into partitions | [PIP-seq](https://doi.org/10.1038/s41587-023-01685-z) |
| Microwell arrays | A cell and a barcoded bead share a small well | Parallel loading in simple devices, sometimes with imaging | Occupancy, cell dimensions, sealing, and transcript diffusion affect recovery | Seq-Well, Microwell-seq [Gierahn et al. (2017)](https://doi.org/10.1038/nmeth.4179), [Han et al. (2018)](https://doi.org/10.1016/j.cell.2018.02.001). |
| Combinatorial indexing | Successive split–pool reactions label intact fixed cells or nuclei with a barcode combination | Large scale without isolating every cell into a separate reaction | Barcode collisions, cell loss during transfers, and fixation-dependent efficiency | sci-RNA-seq, SPLiT-seq [Cao et al. (2017)](https://doi.org/10.1126/science.aam8940), [Rosenberg et al. (2018)](https://doi.org/10.1126/science.aam8999). |

For randomly loaded cells, increasing occupancy increases the probability of multiplets. **Cell recovery** is the fraction of input cells yielding usable profiles. **Molecular capture efficiency** is the fraction of molecules recovered from a cell. Bead loading can be engineered independently of cell loading. [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002), [Klein et al. (2015)](https://doi.org/10.1016/j.cell.2015.04.044), [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049).

**Sampling bias.** Cell recovery can vary by lineage. In adult mouse kidney, Denisenko and colleagues observed a marked loss of epithelial cells after cryopreservation of dissociated cells. A difference in cell-type proportions between fresh and banked specimens can therefore arise during preparation. [Denisenko et al. (2020)](https://doi.org/10.1186/s13059-020-02048-6).

For comparisons between conditions, the donor, animal or independently treated specimen is the biological replicate. Profiling more cells from one specimen improves sampling of that specimen. Estimating variation between specimens requires independent replicates and retention of their identities through pooling and analysis. [Squair et al. (2021)](https://doi.org/10.1038/s41467-021-25960-2).

## 1.2 Development timeline

Dates refer to online publication or the dated journal issue. A citation may give a later issue year. Entries for preprints, product launches, applications, software support and technical documents identify the event being dated. The literature and product documentation were last checked on 12 December 2026.

| Date | Method or milestone | Technical contribution |
| --- | --- | --- |
| 2002-04-16 | Multiple displacement amplification (MDA) | Φ29-mediated strand displacement established a foundation for whole-genome amplification from limited DNA. [Dean et al. (2002)](https://doi.org/10.1073/pnas.082089499). |
| 2004-10-01 | Single-cell MDA | MDA enabled genotyping from individual cells. [Hellani et al. (2004)](https://doi.org/10.1093/molehr/gah114). |
| 2009-04-06 | **Single-cell mRNA-seq** | Transcriptome sequencing from an individual mammalian cell using cDNA tailing and amplification. [Tang et al. (2009)](https://doi.org/10.1038/nmeth.1315). |
| 2011-03-13 | Single-nucleus genome sequencing | Genome-wide copy-number profiling of individual tumor nuclei. [Navin et al. (2011)](https://doi.org/10.1038/nature09807). |
| 2011-05-04 | STRT | Early cell barcoding through template switching and multiplexed 5′-end profiling. [Islam et al. (2011)](https://doi.org/10.1101/gr.110882.110). |
| 2012-07-22 | **Smart-seq** | Improved transcript-body coverage from single-cell RNA inputs. [Ramsköld et al. (2012)](https://doi.org/10.1038/nbt.2282). |
| 2012-08-30 | **CEL-Seq** | Early barcoding and pooling followed by T7-driven in vitro transcription (IVT). [Hashimshony et al. (2012)](https://doi.org/10.1016/j.celrep.2012.08.003). |
| 2012-12-21 | MALBAC | Quasi-linear preamplification for single-cell genome sequencing. [Zong et al. (2012)](https://doi.org/10.1126/science.1229164). |
| 2013-09-22 | **Smart-seq2** | Improved reverse transcription, template switching, and cDNA amplification. A detailed protocol followed in 2014. [Picelli et al. (2013)](https://doi.org/10.1038/nmeth.2639), [Picelli et al. (2014)](https://doi.org/10.1038/nprot.2014.006). |
| 2013-09-25 | **Single-cell Hi-C** | Chromosome-contact libraries from individual cells. [Nagano et al. (2013)](https://doi.org/10.1038/nature12593). |
| 2013-12-22 | **UMI-based single-cell RNA counting** | Molecular labels distinguished independent captured molecules from amplification products. [Islam et al. (2014)](https://doi.org/10.1038/nmeth.2772). |
| 2014-02-14 | MARS-seq | Automated sorting, molecular indexing, and pooled 3′ RNA counting. [Jaitin et al. (2014)](https://doi.org/10.1126/science.1247651). |
| 2014-07-20 | **scBS-seq** | Genome-wide single-cell bisulfite sequencing. [Smallwood et al. (2014)](https://doi.org/10.1038/nmeth.3035). |
| 2015-04-27 | G&T-seq | Physical separation and sequencing of a cell's genome and transcriptome. [Macaulay et al. (2015)](https://doi.org/10.1038/nmeth.3370). |
| 2015-05-07 | **sci-ATAC-seq** | Combinatorial indexing of accessible chromatin. [Cusanovich et al. (2015)](https://doi.org/10.1126/science.aab1601). |
| 2015-05-21 | **Drop-seq**, **inDrop** | Parallel droplet-based transcriptome barcoding. [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002), [Klein et al. (2015)](https://doi.org/10.1016/j.cell.2015.04.044). |
| 2015-06-17 | **Microfluidic scATAC-seq** | Accessible-chromatin profiling in individually isolated cells. [Buenrostro et al. (2015)](https://doi.org/10.1038/nature14590). |
| 2016-04-28 | CEL-Seq2 | Improved sensitivity and simplified library construction for IVT-based counting. [Hashimshony et al. (2016)](https://doi.org/10.1186/s13059-016-0938-8). |
| 2017-01-16 | **10x gel-bead RNA profiling**, MATQ-seq | Scalable gel-bead indexing and, independently, sensitive total-RNA profiling. [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049), [Sheng et al. (2017)](https://doi.org/10.1038/nmeth.4145). |
| 2017-02-13 | Seq-Well | Membrane-sealed microwells for parallel RNA capture. [Gierahn et al. (2017)](https://doi.org/10.1038/nmeth.4179). |
| 2017-04-14 | LIANTI | Transposon insertion coupled to linear genome amplification. [Chen et al. (2017)](https://doi.org/10.1126/science.aak9787). |
| 2017-07-31 | **CITE-seq** | Joint RNA and antibody-derived protein measurements. [Stoeckius et al. (2017)](https://doi.org/10.1038/nmeth.4380). |
| 2017-08-11 | **snmC-seq** | Scalable single-nucleus methylome profiling. [Luo et al. (2017)](https://doi.org/10.1126/science.aan3351). |
| 2017-08-18 | **sci-RNA-seq** | Combinatorial indexing of single-cell transcriptomes. [Cao et al. (2017)](https://doi.org/10.1126/science.aam8940). |
| 2017-08-28 | DroNc-seq | Droplet transcriptomics of isolated nuclei. [Habib et al. (2017)](https://doi.org/10.1038/nmeth.4407). |
| 2017-08-30 | REAP-seq | Oligonucleotide-tagged antibodies and RNA capture yielded paired protein and transcript counts. [Peterson et al. (2017)](https://doi.org/10.1038/nbt.3973). |
| 2017-09-12 | **BD Rhapsody** (platform launch) | The original commercial platform combined microwell capture and molecular indexing for targeted RNA profiling. [BD announcement](https://news.bd.com/2017-09-12-BD-Expands-Genomics-Portfolio-with-New-Single-Cell-Platform-for-RNA-Expression-Analysis-1). |
| 2017-10-18 | **Chromium immune repertoire profiling** (product announcement) | Paired B-cell receptor sequences could be linked to gene expression in the same cell. [10x Genomics announcement](https://s28.q4cdn.com/592666581/files/doc_news/2017/11/8/10x-genomics-announces-addition-unbiased-gene-expression-and-b.pdf). |
| 2017-12-11 | demuxlet | Expressed variants provided donor assignments and evidence of cross-donor doublets. [Kang et al. (2018)](https://doi.org/10.1038/nbt.4042). |
| 2018-02-12 | RamDA-seq | Broad transcript-body coverage of polyadenylated and non-polyadenylated RNA. [Hayashi et al. (2018)](https://doi.org/10.1038/s41467-018-02866-0). |
| 2018-02-22 | Microwell-seq, scNMT-seq | Scalable microwell RNA-seq and joint accessibility–methylation–RNA profiling. [Han et al. (2018)](https://doi.org/10.1016/j.cell.2018.02.001), [Clark et al. (2018)](https://doi.org/10.1038/s41467-018-03149-4). |
| 2018-03-09 | Quartz-Seq2 | Efficient conversion of sequencing reads into UMI counts. [Sasagawa et al. (2018)](https://doi.org/10.1186/s13059-018-1407-3). |
| 2018-03-15 | **SPLiT-seq** | Split–pool ligation barcoding of fixed cells or nuclei. [Rosenberg et al. (2018)](https://doi.org/10.1126/science.aam8999). |
| 2018-07-26 | mcSCRB-seq | Molecular crowding improves plate-based RNA capture. [Bagnoli et al. (2018)](https://doi.org/10.1038/s41467-018-05347-6). |
| 2018-08-07 | Targeted droplet single-cell DNA sequencing | A two-stage droplet workflow recovered multilocus genotypes from individual leukemia cells. [Pellegrino et al. (2018)](https://doi.org/10.1101/gr.232272.117). |
| 2018-08-30 | sci-CAR | Combinatorial indexing paired chromatin accessibility with RNA expression. [Cao et al. (2018)](https://doi.org/10.1126/science.aau0730). |
| 2018-09-20 | snmC-seq2 | Improved single-nucleus methylome library quality. [Luo et al. (2018)](https://doi.org/10.1038/s41467-018-06355-2). |
| 2018-12-19 | **Cell Hashing** | Oligonucleotide-tagged antibodies identified pooled specimens and cross-sample multiplets. [Stoeckius et al. (2018)](https://doi.org/10.1186/s13059-018-1603-1). |
| 2019-01-21 | C1 CAGE | Single-cell capture of capped RNA ends resolved promoter use in microfluidic chambers. [Kouno et al. (2019)](https://doi.org/10.1038/s41467-018-08126-5). |
| 2019-02-20 | **sci-RNA-seq3** | Three-level indexing enables million-cell-scale studies. [Cao et al. (2019)](https://doi.org/10.1038/s41586-019-0969-x). |
| 2019-04-22 | ECCITE-seq | Joint transcripts, proteins, clonotypes, sample tags, and CRISPR-guide readouts. [Mimitou et al. (2019)](https://doi.org/10.1038/s41592-019-0392-0). |
| 2019-04-29 | **CUT&Tag** | Antibody-tethered Tn5 profiling, including a single-cell implementation. [Kaya-Okur et al. (2019)](https://doi.org/10.1038/s41467-019-09982-5). |
| 2019-08-02 | **Droplet scATAC-seq** | Scalable gel-bead barcoding of accessible chromatin. [Satpathy et al. (2019)](https://doi.org/10.1038/s41587-019-0206-z). |
| 2019-09-09 | sn-m3C-seq | Bisulfite sequencing of proximity-ligated DNA linked cytosine modification to chromosome contacts. [Lee et al. (2019)](https://doi.org/10.1038/s41592-019-0547-z). |
| 2019-10 | BD Rhapsody Whole Transcriptome Analysis (WTA) (technical brochure) | A broader RNA assay extended the platform beyond predefined target panels. [BD WTA brochure](https://lp.bd.com/rs/328-BFZ-688/images/201910-BDB20-EU_EN-Genomic_User_Meeting-PDF7-Brochure_BD_Rhapsody_WTA.pdf#page=7). |
| 2019-10-14 | SNARE-seq | A single droplet linked nuclear RNA with tagmented chromatin. [Chen et al. (2019)](https://doi.org/10.1038/s41587-019-0290-0). |
| 2019-10-25 | **DNBelab C4** (technical preprint) | Negative pressure generated droplets for parallel cell and bead partitioning. [Liu et al. (2019), preprint](https://doi.org/10.1101/818450). |
| 2019-11-14 | DLP+ | Direct library preparation and image-guided cell dispensing scaled single-cell genome sequencing. [Laks et al. (2019)](https://doi.org/10.1016/j.cell.2019.10.026). |
| 2020-05-04 | **Smart-seq3** | Full-length coverage combined with 5′ UMI counting. [Hagemann-Jensen et al. (2020)](https://doi.org/10.1038/s41587-020-0497-0). |
| 2020-08-12 | ScNaUmi-seq | Cell barcode and UMI assignment linked nanopore reads to single-cell transcriptomes. [Lebrigand et al. (2020)](https://doi.org/10.1038/s41467-020-17800-6). |
| 2020-09-14 | **Chromium Single Cell Multiome ATAC + Gene Expression** (product introduction) | Two libraries retained the identity of each nucleus, linking accessible chromatin with nuclear RNA. [10x Genomics introduction](https://www.10xgenomics.com/blog/introducing-chromium-single-cell-multiome-atac-gene-expression). |
| 2020-10-23 | **SHARE-seq** | Split–pool indexing linked accessible DNA and transcripts in the same cells. [Ma et al. (2020)](https://doi.org/10.1016/j.cell.2020.09.056). |
| 2020-10-28 | **Tapestri DNA + Protein** (published application) | Joint genotyping and surface-protein profiling connected myeloid clones to immunophenotypes. [Miles et al. (2020)](https://doi.org/10.1038/s41586-020-2864-x). |
| 2021-02-15 | **Paired-Tag** | Combinatorial indexing linked histone modifications to RNA in the same nuclei. [Zhu et al. (2021)](https://doi.org/10.1038/s41592-021-01060-3). |
| 2021-04-09 | TEA-seq | Joint RNA, surface epitopes, and accessibility. [Swanson et al. (2021)](https://doi.org/10.7554/eLife.63632). |
| 2021-05-31 | scifi-RNA-seq | Combinatorial pre-indexing combined with droplet indexing. [Datlinger et al. (2021)](https://doi.org/10.1038/s41592-021-01153-z). |
| 2021-06-03 | ASAP-seq and DOGMA-seq | Accessibility–protein and accessibility–protein–RNA measurements. [Mimitou et al. (2021)](https://doi.org/10.1038/s41587-021-00927-2). |
| 2021-06-07 | PTA | Preferential amplification of primary genomic templates. [Gonzalez-Pena et al. (2021)](https://doi.org/10.1073/pnas.2024176118). |
| 2022-04-14 | **Chromium Fixed RNA Profiling** and **ATAC v2** (commercial announcement) | Fixation and sample multiplexing enabled batched RNA profiling. The same announcement reported the start of ATAC v2 shipments earlier that month. [10x Genomics announcement](https://www.nasdaq.com/press-release/10x-genomics-launches-two-new-products-to-unlock-wider-range-of-samples-for-single). |
| 2022-05-30 | Smart-seq3xpress, FLASH-seq | Lower-volume full-length RNA workflows and streamlined cDNA generation. [Hagemann-Jensen et al. (2022)](https://doi.org/10.1038/s41587-022-01311-4), [Hahaut et al. (2022)](https://doi.org/10.1038/s41587-022-01312-3). |
| 2022-06-27 | VASA-seq | High-throughput, strand-specific total-RNA sequencing. [Salmén et al. (2022)](https://doi.org/10.1038/s41587-022-01361-8). |
| 2022-07-06 | **Singleron GEXSCOPE** (published application) | A lung adenocarcinoma study used the commercial microwell kit for cell barcoding and transcript capture. [Methods in the original study](https://pmc.ncbi.nlm.nih.gov/articles/PMC9299373/). |
| 2023-03-06 | **PIP-seq** (particle-templated instant partition sequencing) | Vortexing cells with barcoded particles and oil generated droplets for RNA capture without a microfluidic chip. This principle underlies Illumina PIPseq chemistry. [Clark et al. (2023)](https://doi.org/10.1038/s41587-023-01685-z). |
| 2023-06-08 | **MAS-ISO-seq** | Programmed cDNA concatenation increases long-read isoform-sequencing throughput. [Al’Khafaji et al. (2023)](https://doi.org/10.1038/s41587-023-01815-7). |
| 2023-08-10 | Droplet Paired-Tag | Droplet barcoding paired chromatin fragments marked by targeted tagmentation with nuclear RNA. [Xie et al. (2023)](https://doi.org/10.1038/s41594-023-01060-1). |
| 2023-08-30 | **Scale Bio Single Cell Methylation Kit** (product announcement) | Combinatorial indexing extended commercial single-cell profiling to bisulfite-based methylome measurements. [Scale Biosciences announcement](https://www.news-medical.net/news/20230830/Scale-Biosciences-Continues-Commercial-Expansion-with-Introduction-of-New-and-Differentiated-Single-Cell-Methylation-and-Single-Cell-RNA-Sequencing-Solutions.aspx). |
| 2023-10-31 | **PacBio Kinnex single-cell RNA kit** (product announcement) | Commercial cDNA concatenation extended long-read throughput for cell-resolved isoform sequencing. [PacBio announcement](https://www.pacb.com/press_releases/pacbio-announces-kinnex-rna-kits-further-scaling-hifi-sequencing-in-full-length-rna-single-cell-rna-and-16s-rrna-applications/). |
| 2024-02-05 | **Chromium GEM-X 3′ v4 and 5′ v3** (product literature) | 10x documented the new Universal chemistries in February. Cell Ranger 8.0 added support in March. [10x Genomics product literature](https://www.10xgenomics.com/library/a7b648), [Cell Ranger release notes](https://www.10xgenomics.com/support/software/cell-ranger/8.0/release-notes/cr-release-notes). |
| 2024-02-09 | SIMPLE-seq | Sequential chemical labeling distinguished 5-methylcytosine and 5-hydroxymethylcytosine in single cells. [Bai et al. (2025)](https://doi.org/10.1038/s41587-024-02148-9). |
| 2024-04-19 | **BD Rhapsody ATAC and ATAC–WTA** (software support) | BD added support for standalone accessibility and paired accessibility–RNA libraries in pipeline v2.2. [BD release notes](https://bd-rhapsody-bioinfo-docs.genomics.bd.com/release_notes.html). |
| 2024-10-18 | **Droplet Hi-C** and Paired Hi-C | Microfluidic indexing scaled contact mapping and enabled joint RNA profiling. [Chang et al. (2025)](https://doi.org/10.1038/s41587-024-02447-1). |
| 2025-01 | **Illumina Single Cell 3′ RNA Prep** (training guide) | The first edition of the Illumina training packet documented the commercial PIPseq workflow. [Illumina training packet, revision history](https://support.illumina.com/content/dam/illumina-support/courses/illumina-single-cell-3-rna-prep-training-packet/illumina-single-cell-3-rna-prep-training-packet-200065159-02.pdf#page=29). |
| 2025-01-11 | inDrops-2 | Updated open droplet platform supporting IVT or template-switching/PCR workflows. [Juzėnas et al. (2025)](https://doi.org/10.1093/nar/gkae1312). |
| 2025-02-24 | **QuantumScale Single Cell RNA** (commercial availability) | Bead-based indexing in microwells expanded the barcode space of a plate-based RNA assay. [Scale Biosciences announcement](https://46116754.fs1.hubspotusercontent-na1.net/hubfs/46116754/Press%20Releases/2025-02-24%20QuantumScale%20Press%20Release.pdf#page=1). |
| 2025-10-22 | **Chromium GEM-X Flex v2** (first guide) | Multiplexed probe-based RNA profiling of fixed specimens on GEM-X. [10x Genomics, CG000834 Rev A, p. 3](https://cdn.10xgenomics.com/image/upload/v1761674234/support-documents/CG000834_GEM-X_Flex_v2_Gene_Expression_UserGuide_Rev_A.pdf#page=3), [technical presentation](https://www.10xgenomics.com/library/c25ac2). |
| 2025-11 | **BioSkryb ResolveDNA** (technical guide) | The 384-reaction guide documents a plate-based workflow for PTA and downstream genome sequencing. [BioSkryb, TAS-087](https://static.bioskryb.com/images/Resolve_DNA_SC_Core_384_Uno_TAS_087_a2533599d9.pdf#page=3). |
| 2026-02-19 | **Parse Evercode Whole Transcriptome v4** (commercial release) | Updated split–pool chemistry and bead-based handling for fixed specimens. [Evercode v4 release](https://www.parsebiosciences.com/news/parse-biosciences-launches-evercode-whole-transcriptome-v4/). |
| 2026-03-31 | TotalX | Droplet capture and ribosomal cDNA depletion extended profiling to coding and noncoding RNA. [Isakova et al. (2026)](https://doi.org/10.1038/s41587-026-03068-6). |
| 2026-04-01 | CHARM | Four molecular readouts linked chromatin contacts, histone modification, accessibility and transcription. [Chen et al. (2026)](https://doi.org/10.1038/s41586-026-10322-z). |
| 2026-06-08 | **GEM-X Epi Multiome** (user guide revision) | The revised manual describes transposition, barcoding and construction of nuclear RNA and ATAC libraries. [10x Genomics, CG001689 Rev C, p. 3](https://cdn.10xgenomics.com/image/upload/v1781123287/support-documents/CG001689_GEMX_Epi_Multiome_UserGuide--Rev_C.pdf#page=3). |
| 2026-08-12 | OneCell CUT&Tag | Joint profiling linked chromatin, transcripts and surface markers in selected cells. [Schwager et al. (2026)](https://doi.org/10.1038/s41587-026-03259-1). |
| 2026-09 | **BD Rhapsody ATAC–WTA Next** (protocol revision) | BD documented accessibility, whole-transcriptome and sample-tag libraries from a common capture workflow. [BD, 23-25007(02)](https://www.bdbiosciences.com/content/dam/bdb/marketing-documents/resources-pdf-folder/atac-wta-smk-library-preparation-protocol.pdf#page=1). |
| 2026-09-16 | **Tapestri Triomics** (product announcement) | Targeted DNA, RNA and antibody-tag measurements were combined in a single-cell assay. [Mission Bio announcement](https://www.missionbio.com/press/triomics-announcement). |
| 2026-10-15 | Msc-RRBS (protocol) | Indexed adapters enabled multiplexed analysis of bisulfite-converted restriction fragments from individual cells. [Liu et al. (2026)](https://doi.org/10.1038/s41596-026-01452-9). |
| 2026-10-27 | dscNanoATAC and dscNanoCUT | Droplet indexing and nanopore sequencing extended accessibility and histone profiling to long fragments. [Lu et al. (2026)](https://doi.org/10.1038/s41421-026-00928-y). |

# 2. Single-cell and single-nucleus RNA sequencing

Single-cell RNA sequencing (scRNA-seq) methods differ in how they assign transcripts to cells and which regions of each RNA molecule they recover. End-tag assays count genes economically across large populations. Transcript-body coverage adds splice-junction information, while long reads can link distant exons on one captured cDNA. Probe-pair assays take a different route by counting hybridization products for predefined targets. These distinctions persist even when the assays use the same instrument. [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049), [Hagemann-Jensen et al. (2020)](https://doi.org/10.1038/s41587-020-0497-0), [Al’Khafaji et al. (2023)](https://doi.org/10.1038/s41587-023-01815-7), [Flex v2 guide](https://cdn.10xgenomics.com/image/upload/q_auto/v1779380798/support-documents/CG000834_GEM-X_Flex_v2_Gene_Expression_UserGuide_Rev_C.pdf).

| Study objective | Suitable assay design | Decisive constraint |
| --- | --- | --- |
| Survey cell states across fresh specimens | Chromium Universal 3′, Rhapsody WTA, GEXSCOPE or PIPseq | Sampling of each population and gene detection at the available depth determine which states can be resolved. [10x GEM-X 3′ guide](https://www.10xgenomics.com/support/universal-three-prime-gene-expression/documentation/steps/library-prep/gem-x-universal-3-prime-gene-expression-v-4-4-plex-reagent-kits-with-feature-barcode-technology-for-cell-surface-protein), [BD WTA protocol](https://www.bdbiosciences.com/content/dam/bdb/marketing-documents/resources-pdf-folder/protocol-rhapsody-wta-sample-tag.pdf), [GEXSCOPE kit specifications](https://singleron.bio/products/gexscope-single-cell/), [Illumina T100 guide](https://support-docs.illumina.com/LP/PIPseqT100/200063184_01-illumina-single-cell-rna-t100.pdf), [De Simone et al. (2025)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11754665/). |
| Recover expression profiles from formalin-fixed, paraffin-embedded (FFPE) tissue | Chromium Flex with the specified FFPE nuclei preparation | The probe set must cover the genes of interest. [Flex sample requirements, p. 14](https://cdn.10xgenomics.com/image/upload/q_auto/v1780510830/support-documents/CG000841_GEM-X_Flex_v2_Singleplex_Gene_Protein_Expression_UserGuide_RevC.pdf#page=14), [Flex v2 guide](https://cdn.10xgenomics.com/image/upload/q_auto/v1779380798/support-documents/CG000834_GEM-X_Flex_v2_Gene_Expression_UserGuide_Rev_C.pdf). |
| Compare many specimens collected over time | Evercode WT or multiplexed Flex | Both accommodate fixation. Evercode labels reverse-transcribed RNA, whereas Flex measures probe-pair products. [Evercode workflow, p. 4](https://resources.parsebiosciences.com/hubfs/Marketing%20Assets%20%28External%20Files%29/Technical%20Brochures/Evercode%20WT%20Tech%20Brochure%20v4.pdf#page=4), [Flex v2 guide](https://cdn.10xgenomics.com/image/upload/q_auto/v1779380798/support-documents/CG000834_GEM-X_Flex_v2_Gene_Expression_UserGuide_Rev_C.pdf). |
| Link lymphocyte states to expressed receptor chains | Chromium Universal 5′ with V(D)J enrichment | Chain pairing requires the receptor library and adequate recovery of both chains. [10x GEM-X 5′ guide](https://cdn.10xgenomics.com/image/upload/v1755279279/support-documents/CG000770_GEM-X_Universal_5_v3_4-plex_OCM_UserGuide_RevB.pdf), [Mimitou et al. (2019)](https://doi.org/10.1038/s41592-019-0392-0). |
| Examine splicing in selected cells | Plate-based Smart-seq3 for junction evidence, or Kinnex on compatible Chromium cDNA for long-range exon connectivity | The informative unit is a read or cDNA spanning the relevant exons. A gene-level UMI count cannot resolve the structure. [Hagemann-Jensen et al. (2020)](https://doi.org/10.1038/s41587-020-0497-0), [Al’Khafaji et al. (2023)](https://doi.org/10.1038/s41587-023-01815-7), [PacBio Kinnex guide](https://www.pacb.com/wp-content/uploads/Procedure-checklist-Preparing-Kinnex-libraries-using-Kinnex-single-cell-RNA-kit.pdf). |

In Chromium workflows, a gel bead in emulsion (GEM) is a droplet containing a barcoded gel bead. Barcode lengths in the table refer to the segments that encode identity. A sequencing read may also include a primer, spacer or cDNA insert. Read layouts depend on the chemistry version.

| Assay and version | RNA coverage | Cell and molecular indexing | Library design or demonstrated scale |
| --- | --- | --- | --- |
| Smart-seq2 | Polyadenylated transcript bodies | Well-specific library index, no UMI | Short-read sequencing of full-length cDNA in separate per-cell libraries [Picelli et al. (2014)](https://doi.org/10.1038/nprot.2014.006). |
| Smart-seq3 | Transcript body plus 5′ tags | Well index and 8 nt 5′ UMI | UMI-bearing and internal reads coexist [Hagemann-Jensen et al. (2020)](https://doi.org/10.1038/s41587-020-0497-0). |
| CEL-Seq2 | Strand-specific 3′ tags | 6 nt CB and 6 nt UMI | Approximately threefold sensitivity improvement over CEL-Seq in the original comparison [Hashimshony et al. (2016)](https://doi.org/10.1186/s13059-016-0938-8). |
| Drop-seq | 3′ tags | 12 nt CB and 8 nt UMI | 44,808 retinal cells across the original study [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002). |
| Original 10x gel-bead assay, 2017 | 3′ tags | 14 nt CB and 10 nt UMI | Approximately 68,000 peripheral blood mononuclear cells (PBMCs) across the demonstration dataset [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049). |
| GEM-X Universal 3′ v4 | 3′ tags | 16 nt CB and 12 nt UMI | Read 1 carries both identifiers. Read 2 samples the cDNA insert. [10x Genomics, CG000768](https://cdn.10xgenomics.com/image/upload/v1755279275/support-documents/CG000768_GEM-X_Universal_3_v4_4-plex_OCM_UserGuide_Rev_B.pdf#page=19). |
| GEM-X Universal 5′ v3 | 5′ tags | 16 nt CB and 12 nt UMI | A barcoded template-switching oligonucleotide labels the cDNA. [10x Genomics, CG000770](https://cdn.10xgenomics.com/image/upload/v1755279279/support-documents/CG000770_GEM-X_Universal_5_v3_4-plex_OCM_UserGuide_RevB.pdf#page=20). |
| GEM-X Flex v2, multiplexed gene expression | Ligated probe pairs | 16 nt GEM barcode, 10 nt sample barcode and 12 nt UMI | Read 1 carries the GEM barcode and UMI. In the layout shown, Read 2 identifies the ligated probe and sample. [10x Genomics, CG000835](https://cdn.10xgenomics.com/image/upload/q_auto/v1779380910/support-documents/CG000835_GEM-X_Flex_v2_Gene_Protein_Expression_UserGuide_Rev_C.pdf#page=29). |
| SPLiT-seq | Gene counting from oligo(dT)/random-primed RNA | UMI plus combinatorial indexes | 156,049 nuclei in the mouse nervous-system study [Rosenberg et al. (2018)](https://doi.org/10.1126/science.aam8999). |
| sci-RNA-seq3 | Predominantly 3′ counting | UMI plus three indexing levels | Approximately 2 million embryonic cells [Cao et al. (2019)](https://doi.org/10.1038/s41586-019-0969-x). |
| VASA-seq | Strand-specific transcript-body coverage | Unique fragment identifier | Fragmentation precedes labeling, so a single transcript can contribute multiple counts [Salmén et al. (2022)](https://doi.org/10.1038/s41587-022-01361-8). |

**Interpreting benchmarks.** Recovery measures how many input cells yield usable libraries. Sensitivity can be compared by counting genes detected in the same cell type at a common read depth. Sequencing saturation estimates how often further sequencing would resample molecules already represented in the library. A library with few distinct molecules can saturate quickly. [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049), [Ding et al. (2020)](https://doi.org/10.1038/s41587-020-0465-8).

De Simone and colleagues evaluated nine commercial kits using blood from a single donor. Chromium Fixed RNA Profiling ranked highest on their composite measure of analytical performance. That score combined several properties of the data. For a study of rare lymphocytes, the number of those cells recovered and the detection rate of their defining markers may be more informative. [De Simone et al. (2025)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11754665/).

Elz and colleagues compared seven chemistries in PBMCs from two donors. The comparison included Next GEM 3′ v3.1, GEM-X 3′ v4, Next GEM Flex, Evercode WT v3, Scale, Fluent PIPseq v4 and Fluent PIPseq V. In a separate comparison using T cells from four donors, both Chromium 5′ v2 and v3 recovered paired T-cell receptor α and β chains more frequently than Parse TCR v2. These results apply to the tested kits. The study did not evaluate GEM-X Flex v2, Evercode WT v4 or QuantumScale. [Elz et al. (2026)](https://pmc.ncbi.nlm.nih.gov/articles/PMC12770963/).

## 2.1 Single-cell mRNA-seq and STRT

| Method | Principle | Advantages | Limitations |
| --- | --- | --- | --- |
| Tang's original mRNA-seq | Oligo(dT) reverse transcription, poly(A) tailing of first-strand cDNA, second-strand synthesis, and PCR | Established transcriptome sequencing at single-cell input | Labor-intensive, with amplification and transcript-length biases and no UMI [Tang et al. (2009)](https://doi.org/10.1038/nmeth.1315). |
| STRT | Cell barcodes introduced by template switching, followed by early pooling and 5′-end enrichment | Multiplexed transcriptional profiling | End-biased coverage. The original implementation lacked the UMIs used in later variants [Islam et al. (2011)](https://doi.org/10.1101/gr.110882.110). |

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/tang-mrna.jpg" alt="The original single-cell mRNA-seq workflow adds a poly(A) tail to first-strand cDNA before amplification." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 4.</strong> The original single-cell mRNA-seq workflow adds a poly(A) tail to first-strand cDNA before amplification. <a href="https://www.nature.com/articles/nmeth.1315/figures/1">Tang et al. (2009), Fig. 1</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/strt.jpg" alt="STRT introduces a well-specific tag during template switching so that cDNA from different cells can be pooled." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 5.</strong> STRT introduces a well-specific tag during template switching so that cDNA from different cells can be pooled. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC3129258/#F1">Islam et al. (2011), Fig. 1</a>.
    </figcaption>
</figure>

## 2.2 Smart-seq and Smart-seq2

**Principle and workflow.** Smart-seq used template switching to improve coverage across the transcript body. Smart-seq2 refined reverse transcription and cDNA amplification. [Ramsköld et al. (2012)](https://doi.org/10.1038/nbt.2282), [Picelli et al. (2013)](https://doi.org/10.1038/nmeth.2639), [Picelli et al. (2014)](https://doi.org/10.1038/nprot.2014.006).

1. Isolate one cell into lysis buffer and anneal an anchored oligo(dT) primer to polyadenylated RNA.
2. Reverse-transcribe RNA with a Moloney murine leukemia virus-derived reverse transcriptase. Betaine, optimized Mg²⁺ conditions, and a template-switching oligonucleotide (TSO) containing a terminal locked nucleic acid improve cDNA generation and template switching.
3. Amplify cDNA using the common sequences introduced by the oligo(dT) primer and TSO. The reverse transcriptase provides the terminal transferase activity needed for template switching.
4. Purify and assess amplified cDNA, then use Tn5 tagmentation to fragment it and introduce sequencing adapters.
5. Add sample indexes by PCR and pool indexed libraries for sequencing. Each cell remains separate until its identity is encoded.

**Technical features.** The original Smart-seq2 design recovers sequence throughout polyadenylated transcripts. Its libraries lack UMIs and usually do not preserve strand orientation. Cell identity is normally encoded by the library index. The method accommodates selected cells in individual wells and standard multiwell formats. [Picelli et al. (2014)](https://doi.org/10.1038/nprot.2014.006).

**Advantages.** Sensitive gene detection and transcript-body coverage support splice-junction analysis, expressed-variant interrogation, and reconstruction of expressed immune-receptor sequences. Off-the-shelf reagents and open chemistry permit adaptation. [Picelli et al. (2013)](https://doi.org/10.1038/nmeth.2639).

**Limitations.** Per-cell handling and deeper sequencing requirements limit scale. Without UMIs, the contribution of PCR duplicates is difficult to quantify. Reverse-transcription bias and incomplete coverage also affect abundance estimates. Non-polyadenylated RNA is poorly represented, and short reads cannot unambiguously resolve all isoforms. [Picelli et al. (2013)](https://doi.org/10.1038/nmeth.2639), [Picelli et al. (2014)](https://doi.org/10.1038/nprot.2014.006).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/smart-seq2.jpg" alt="Smart-seq2 follows one cell from lysis through reverse transcription, cDNA amplification and library construction." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 6.</strong> Smart-seq2 follows one cell from lysis through reverse transcription, cDNA amplification and library construction. <a href="https://www.nature.com/articles/nprot.2014.006/figures/1">Picelli et al. (2014), Fig. 1</a>.
    </figcaption>
</figure>

## 2.3 Smart-seq3, Smart-seq3xpress and FLASH-seq

**Principle and workflow.** Smart-seq3 retains oligo(dT)-initiated reverse transcription and transcript-body coverage but introduces an **8 nt UMI in the TSO**. Following cDNA amplification and controlled tagmentation, libraries contain both 5′ UMI-bearing fragments and internal fragments. The 5′ reads support molecular counting, while internal reads provide transcript-body information. Molecule reconstruction uses linked sequence information and is incomplete for many transcripts. [Hagemann-Jensen et al. (2020)](https://doi.org/10.1038/s41587-020-0497-0).

**Smart-seq3xpress** reduces reaction volumes and simplifies handling while retaining the combination of 5′ UMI counting and transcript-body coverage. [Hagemann-Jensen et al. (2020)](https://doi.org/10.1038/s41587-020-0497-0), [Hagemann-Jensen et al. (2022)](https://doi.org/10.1038/s41587-022-01311-4).

**Advantages.** Smart-seq3 combines molecular counts with allele and isoform information. It improved sensitivity over Smart-seq2 in the original comparison. [Hagemann-Jensen et al. (2020)](https://doi.org/10.1038/s41587-020-0497-0).

**Limitations.** Internal fragments lack the 5′ UMI, so their assignment to individual molecules depends on informative sequence and coverage. Plate handling, poly(A) selection and incomplete reverse transcription also constrain the analysis. [Hagemann-Jensen et al. (2020)](https://doi.org/10.1038/s41587-020-0497-0).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/smart-seq3.png" alt="Smart-seq3 generates both UMI-bearing 5′ reads and internal transcript reads." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 7.</strong> Smart-seq3 generates both UMI-bearing 5′ reads and internal transcript reads. <a href="https://www.nature.com/articles/s41587-020-0497-0/figures/1">Hagemann-Jensen et al. (2020), Fig. 1</a>.
    </figcaption>
</figure>

FLASH-seq streamlines reverse transcription and cDNA preamplification for rapid, miniaturized full-length sequencing of polyadenylated RNA. An optional UMI design enables molecular counting. [Hahaut et al. (2022)](https://doi.org/10.1038/s41587-022-01312-3).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/flash-seq.png" alt="The FLASH-seq diagram compares the standard and low-amplification routes from single-cell RNA to a sequencing library." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 8.</strong> The FLASH-seq diagram compares the standard and low-amplification routes from single-cell RNA to a sequencing library. <a href="https://www.nature.com/articles/s41587-022-01312-3/figures/1">Hahaut et al. (2022), Fig. 1</a>.
    </figcaption>
</figure>

## 2.4 CEL-Seq, CEL-Seq2 and related plate-based counting methods

**CEL-Seq2 workflow.** [Hashimshony et al. (2012)](https://doi.org/10.1016/j.celrep.2012.08.003), [Hashimshony et al. (2016)](https://doi.org/10.1186/s13059-016-0938-8).

1. Isolate cells into wells or microfluidic chambers and reverse-transcribe poly(A) RNA using a primer containing a cell barcode, UMI, oligo(dT), and T7 promoter sequence.
2. Pool barcoded products and synthesize double-stranded cDNA containing a functional T7 promoter.
3. Amplify by IVT, fragment amplified RNA, and reverse-transcribe it again.
4. Complete sequencing adapters by PCR to obtain strand-specific 3′ counting libraries.

The published CEL-Seq2 design uses **6 nt cell barcodes and 6 nt UMIs**. Shorter primers, optimized enzymes, and removal of a ligation step improve sensitivity relative to CEL-Seq. [Hashimshony et al. (2016)](https://doi.org/10.1186/s13059-016-0938-8).

**Advantages.** Early pooling reduces per-cell handling. UMIs support molecular counting, and the main amplification step uses linear RNA synthesis. [Hashimshony et al. (2012)](https://doi.org/10.1016/j.celrep.2012.08.003), [Hashimshony et al. (2016)](https://doi.org/10.1186/s13059-016-0938-8).

**Limitations.** Multiple enzymatic stages can lose material, IVT increases elapsed preparation time, and end-tag sequencing gives little transcript-isoform information. IVT does not remove reverse-transcription bias. [Hashimshony et al. (2016)](https://doi.org/10.1186/s13059-016-0938-8).

MARS-seq and mcSCRB-seq both assign identifiers in plates, but they use different amplification strategies.

| Method | Principle | Advantages | Limitations |
| --- | --- | --- | --- |
| MARS-seq | FACS into wells, early molecular/cellular barcoding, pooling, T7 IVT, and 3′ counting | Links sorted-cell metadata with scalable molecular counting | Requires sorting and automation and provides end-tag counts [Jaitin et al. (2014)](https://doi.org/10.1126/science.1247651). |
| mcSCRB-seq | Barcoded oligo(dT) reverse transcription under molecular-crowding conditions, template switching, early pooling, and PCR | Sensitive, economical plate-based counting. The original reaction used 7.5% PEG 8000 | 3′ enrichment of poly(A) RNA and sensitivity to liquid handling [Bagnoli et al. (2018)](https://doi.org/10.1038/s41467-018-05347-6). |

Quartz-Seq2 uses barcoded reverse transcription, optimized cDNA tailing and second-strand synthesis to generate 3′ UMI counts. The chemistry uses shallow sequencing efficiently but requires multiwell processing and provides limited transcript-body coverage. [Sasagawa et al. (2018)](https://doi.org/10.1186/s13059-018-1407-3).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/cel-seq2.jpg" alt="The CEL-Seq2 schematic locates early pooling and T7 in vitro transcription within the library workflow." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 9.</strong> The CEL-Seq2 schematic locates early pooling and T7 in vitro transcription within the library workflow. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC4848782/#Fig1">Hashimshony et al. (2016), Fig. 1</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/quartz-seq2.jpg" alt="Quartz-Seq2 combines plate sorting, barcoded reverse transcription and cDNA tailing to generate 3′ tags." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 10.</strong> Quartz-Seq2 combines plate sorting, barcoded reverse transcription and cDNA tailing to generate 3′ tags. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC5845169/#Fig1">Sasagawa et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

## 2.5 Drop-seq

**Principle and workflow.** Single cells and oligo(dT)-coated microparticles enter droplets, where cells lyse and RNA hybridizes to bead-bound primers. **Reverse transcription occurs after emulsion breakage**, on pooled beads. Template switching, PCR, and tagmentation produce 3′-enriched libraries. [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002).

**Technical features.** The original bead oligonucleotide contains a **12 nt cell barcode and 8 nt UMI**. The study profiled 44,808 mouse retinal cells across multiple runs. [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002).

**Advantages.** Open methodology, inexpensive capture reagents, and parallel gene counting.

**Limitations.** Random co-loading of cells and beads wastes input material. Bead quality and microfluidic operation influence performance. Ambient RNA and multiplets remain important, and 3′ counting provides limited isoform resolution. [Macosko et al. (2015)](https://doi.org/10.1016/j.cell.2015.05.002).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/drop-seq.jpg" alt="Drop-seq captures mRNA inside droplets. Reverse transcription takes place on pooled beads after the emulsion is broken." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 11.</strong> Drop-seq captures mRNA inside droplets. Reverse transcription takes place on pooled beads after the emulsion is broken. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC4481139/#F1">Macosko et al. (2015), Fig. 1</a>.
    </figcaption>
</figure>

## 2.6 inDrop and inDrops-2

**inDrop.** Deformable hydrogel beads carry photocleavable barcoded primers. Co-encapsulation places a cell and bead in a droplet. Light releases primers for in-droplet reverse transcription. Cell barcodes, UMIs, and a T7 promoter enable pooled in vitro transcription (IVT) amplification and 3′ RNA counting. High bead occupancy improves productive partitioning, but bead synthesis, photorelease, emulsion stability, and multistep IVT library preparation add complexity. [Klein et al. (2015)](https://doi.org/10.1016/j.cell.2015.04.044).

**inDrops-2.** The updated platform supports both IVT and template-switching/PCR branches, including preserved-cell workflows. The paper reports approximately **5,000 cells min⁻¹** processing and lower preparation costs in its own comparisons. Processing rate is not the rate of recovered, quality-filtered transcriptomes. The method requires custom microfluidics, and performance depends on local implementation. [Juzėnas et al. (2025)](https://doi.org/10.1093/nar/gkae1312).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/indrop.jpg" alt="In the original inDrop workflow, light releases the bead primers and reverse transcription occurs inside the droplet." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 12.</strong> In the original inDrop workflow, light releases the bead primers and reverse transcription occurs inside the droplet. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC4441768/#F1">Klein et al. (2015), Fig. 1</a>.
    </figcaption>
</figure>

## 2.7 Chromium 3′ gene expression

**Principle and workflow.** Cells, reverse-transcription reagents, and barcoded gel beads are partitioned into gel beads-in-emulsion (GEMs). Bead dissolution releases primers carrying a cell barcode, UMI, and oligo(dT). Lysis and reverse transcription occur inside GEMs. After emulsion breakage, pooled cDNA is amplified, fragmented, and converted into 3′-enriched libraries. [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049).

**Barcode structure.** The original 2017 system used a **14 nt cell barcode and a 10 nt UMI**. In GEM-X Universal 3′ v4, the first 16 bases of Read 1 encode the cell barcode and the next 12 encode the UMI. Read 2 provides the transcript sequence used for gene assignment. Parsing a v4 library with the original layout would assign the wrong bases to both identifiers. [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049), [10x Genomics, CG000768 Rev B](https://cdn.10xgenomics.com/image/upload/v1755279275/support-documents/CG000768_GEM-X_Universal_3_v4_4-plex_OCM_UserGuide_Rev_B.pdf#page=19).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/universalthree.jpg" alt="Read 1 covers the 10x barcode and UMI. Read 2 covers the insert." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 13.</strong> GEM-X Universal 3′ v4 library structure. The i5 and i7 indexes identify the sequencing library, whereas the 28 bases of Read 1 identify the bead and molecule. <a href="https://cdn.10xgenomics.com/image/upload/v1755279275/support-documents/CG000768_GEM-X_Universal_3_v4_4-plex_OCM_UserGuide_Rev_B.pdf#page=19">10x Genomics, CG000768 Rev B, p. 19</a>.
    </figcaption>
</figure>

**Advantages.** Parallel capture and shared reactions support large cell surveys with relatively little per-cell handling.

**Limitations.** End-tag libraries provide limited isoform information. Ambient RNA, multiplets, cell loss, and variable RNA capture affect usable profiles. Greater loading does not translate directly into proportional recovery of singlets. [Zheng et al. (2017)](https://doi.org/10.1038/ncomms14049).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/chromium-3prime.jpg" alt="The original 10x workflow partitions cells with barcoded gel beads before pooled cDNA amplification." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 14.</strong> The original 10x workflow partitions cells with barcoded gel beads before pooled cDNA amplification. <a href="https://www.nature.com/articles/ncomms14049/figures/1">Zheng et al. (2017), Fig. 1</a>.
    </figcaption>
</figure>

**On-chip multiplexing.** In the four-sample GEM-X Universal 3′ v4 format, each specimen enters a separate channel with its own set of bead barcodes. The resulting emulsions can be collected together because the set to which each barcode belongs identifies the input channel. Compatible antibody tags add surface-protein measurements. [10x Genomics, on-chip multiplexing](https://cdn.10xgenomics.com/image/upload/v1755279275/support-documents/CG000768_GEM-X_Universal_3_v4_4-plex_OCM_UserGuide_Rev_B.pdf#page=38), [10x GEM-X 3′ guide](https://www.10xgenomics.com/support/universal-three-prime-gene-expression/documentation/steps/library-prep/gem-x-universal-3-prime-gene-expression-v-4-4-plex-reagent-kits-with-feature-barcode-technology-for-cell-surface-protein), [Stoeckius et al. (2017)](https://doi.org/10.1038/nmeth.4380).

## 2.8 Chromium 5′ gene expression and paired V(D)J sequencing

**Principle and workflow.** In GEM-X Universal 5′ v3, an oligo(dT) primer initiates reverse transcription at the poly(A) tail. The bead supplies a template-switching oligonucleotide carrying the 16 nt cell barcode and 12 nt UMI. Template switching incorporates these identifiers as reverse transcription reaches the RNA 5′ end. Amplified cDNA can then be divided between gene-expression and immune-receptor libraries. [10x Genomics, CG000770 Rev B](https://cdn.10xgenomics.com/image/upload/v1755279279/support-documents/CG000770_GEM-X_Universal_5_v3_4-plex_OCM_UserGuide_RevB.pdf#page=20).

**Receptor pairing.** Enrichment primers directed against constant regions recover T-cell receptor (TCR) or B-cell receptor (BCR) transcripts. Assembly of the enriched variable, diversity and joining (V(D)J) sequences permits pairing of expressed chains by cell barcode. For example, an αβ T cell can contribute an α chain, a β chain and a gene-expression profile with the same cellular identity. [10x GEM-X 5′ guide](https://cdn.10xgenomics.com/image/upload/v1755279279/support-documents/CG000770_GEM-X_Universal_5_v3_4-plex_OCM_UserGuide_RevB.pdf), [Mimitou et al. (2019)](https://doi.org/10.1038/s41592-019-0392-0).

**Limitations.** A 5′ gene-expression library alone is not a full-length receptor library. Chain recovery depends on expression, enrichment, and sequencing coverage. Doublets and multiple expressed chains complicate pairing. Antigen specificity is not directly measured by receptor sequencing. [Mimitou et al. (2019)](https://doi.org/10.1038/s41592-019-0392-0).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/u5-workflow.png" alt="In a 5′ GEM, template switching connects the bead barcode and UMI to the transcript-derived cDNA." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 15.</strong> In a 5′ GEM, template switching connects the bead barcode and UMI to the transcript-derived cDNA. <a href="https://cdn.10xgenomics.com/image/upload/v1755279279/support-documents/CG000770_GEM-X_Universal_5_v3_4-plex_OCM_UserGuide_RevB.pdf#page=20">10x Genomics, CG000770 Rev B, p. 20</a>.
    </figcaption>
</figure>

## 2.9 Chromium GEM-X Flex v2

**Probe recognition.** Two probes hybridize to adjacent sequences on a target RNA in a fixed cell or nucleus. Ligation joins the matched pair. Barcoding and amplification convert the ligated probe product into a countable molecule. A count therefore depends on the presence and integrity of the targeted sequence. The standard library cannot reveal a novel splice junction outside the probe design. [Flex v2 gene-expression guide](https://cdn.10xgenomics.com/image/upload/q_auto/v1779380798/support-documents/CG000834_GEM-X_Flex_v2_Gene_Expression_UserGuide_Rev_C.pdf).

**Sample identity.** In multiplexed Flex v2, the **sample barcode and GEM barcode together** identify a cell profile. Cells from separately labeled specimens that share a GEM can be distinguished by their sample barcodes. Two cells bearing the same sample barcode in that GEM remain a potential doublet. The UMI distinguishes captured probe products within each profile. The guide illustrates the sample barcode in Read 2 and also documents an alternative Read 1 configuration. [Flex v2 read structure, CG000835 Rev C](https://cdn.10xgenomics.com/image/upload/q_auto/v1779380910/support-documents/CG000835_GEM-X_Flex_v2_Gene_Protein_Expression_UserGuide_Rev_C.pdf#page=29), [Cell loading and multiplets, p. 40](https://cdn.10xgenomics.com/image/upload/q_auto/v1779380910/support-documents/CG000835_GEM-X_Flex_v2_Gene_Protein_Expression_UserGuide_Rev_C.pdf#page=40).

**Specimen choice.** Fixation allows material collected on different days to be processed together. The gene-expression workflow accepts nuclei prepared from FFPE sections. Measuring protein concurrently requires compatible antibody labeling before fixation. [Flex sample requirements, p. 14](https://cdn.10xgenomics.com/image/upload/q_auto/v1780510830/support-documents/CG000841_GEM-X_Flex_v2_Singleplex_Gene_Protein_Expression_UserGuide_RevC.pdf#page=14).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/flex-workflow.png" alt="In Flex, the hybridized probe pair is ligated before the bead oligonucleotide adds the cellular barcode and UMI." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 16.</strong> In Flex, the hybridized probe pair is ligated before the bead oligonucleotide adds the cellular barcode and UMI. <a href="https://cdn.10xgenomics.com/image/upload/v1761674385/support-documents/CG000835_GEM-X_Flex_v2_Gene_Protein_Expression_UserGuide_Rev_A.pdf#page=23">10x Genomics, CG000835 Rev A, p. 23</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/flex-readstructure.jpg" alt="The sample barcode lies between a capture sequence and a constant sequence in the probe library." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 17.</strong> Multiplexed Flex v2 gene-expression library. The sample barcode within the construct distinguishes specimens pooled before GEM generation. The outer i5 and i7 indexes identify the library. <a href="https://cdn.10xgenomics.com/image/upload/q_auto/v1779380910/support-documents/CG000835_GEM-X_Flex_v2_Gene_Protein_Expression_UserGuide_Rev_C.pdf#page=29">10x Genomics, CG000835 Rev C, p. 29</a>.
    </figcaption>
</figure>

## 2.10 SPLiT-seq, sci-RNA-seq and scifi-RNA-seq

**SPLiT-seq workflow.** Fixed, permeabilized cells or nuclei remain intact during successive labeling reactions. A well-specific reverse-transcription barcode is followed by two split–pool ligation rounds. After lysis and sublibrary preparation, PCR introduces an additional index. Each cell is identified by its barcode combination. The original method used oligo(dT) and random primers and profiled **156,049 mouse brain/spinal-cord nuclei**. [Rosenberg et al. (2018)](https://doi.org/10.1126/science.aam8999).

**sci-RNA-seq workflow.** The original method combines indexed in situ reverse transcription with pooling, redistribution by sorting, second-strand synthesis/tagmentation, and PCR indexing. sci-RNA-seq3 introduces three indexing levels—reverse transcription, ligation, and PCR—and demonstrated approximately **2 million mouse embryonic cells**. [Cao et al. (2017)](https://doi.org/10.1126/science.aam8940), [Cao et al. (2019)](https://doi.org/10.1038/s41586-019-0969-x).

**Advantages.** Large barcode spaces enable high throughput without one-cell-per-well isolation. The first indexing round can encode samples, and fixed material facilitates batching.

**Limitations.** Two cells can acquire the same complete barcode combination. Fixation, permeabilization, washing, and pooling can reduce RNA recovery or selectively lose cells. As more cells share a fixed barcode space, collisions become more frequent. [Rosenberg et al. (2018)](https://doi.org/10.1126/science.aam8999), [Cao et al. (2017)](https://doi.org/10.1126/science.aam8940), [Cao et al. (2019)](https://doi.org/10.1038/s41586-019-0969-x).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/sci-rna-seq3.png" alt="Cao and colleagues applied sci-RNA-seq3 to profile mouse embryonic development." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 18.</strong> Cao and colleagues applied sci-RNA-seq3 to profile mouse embryonic development. <a href="https://www.nature.com/articles/s41586-019-0969-x/figures/1">Cao et al. (2019), Fig. 1</a>.
    </figcaption>
</figure>

scifi-RNA-seq adds an index inside nuclei before droplet partitioning. Distinct pre-indexes allow several nuclei to share one droplet, increasing throughput. Nuclei with the same pre-index in the same droplet remain indistinguishable. [Datlinger et al. (2021)](https://doi.org/10.1038/s41592-021-01153-z).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/split-seq.jpg" alt="The sequence of wells visited by a fixed cell or nucleus determines its SPLiT-seq barcode." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 19.</strong> The sequence of wells visited by a fixed cell or nucleus determines its SPLiT-seq barcode. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC7643870/#F1">Rosenberg et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/scifi-rna.png" alt="In scifi-RNA-seq, a first index is added before nuclei enter droplets, so one droplet can contain multiple distinguishable nuclei." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 20.</strong> In scifi-RNA-seq, a first index is added before nuclei enter droplets, so one droplet can contain multiple distinguishable nuclei. <a href="https://www.nature.com/articles/s41592-021-01153-z/figures/1">Datlinger et al. (2021), Fig. 1</a>.
    </figcaption>
</figure>

## 2.11 Seq-Well and Microwell-seq

| Method | Principle and representative parameters | Advantages | Limitations |
| --- | --- | --- | --- |
| Seq-Well | Cells and barcoded beads occupy subnanoliter wells. A semipermeable membrane retains macromolecules during lysis while allowing reagent exchange. Recovered beads undergo pooled reverse transcription and library preparation. | Portable hardware with thousands of cells per array in the original study | Loading and membrane sealing affect recovery. Coverage is concentrated at 3′ ends [Gierahn et al. (2017)](https://doi.org/10.1038/nmeth.4179). |
| Microwell-seq | An agarose array with approximately 10⁵ wells receives cells and barcoded magnetic beads. Captured RNA undergoes reverse transcription, amplification, and 3′ library enrichment. The original workflow loaded approximately 5,000–10,000 cells per array. | Simple fabrication and low-cost parallel processing | Cell/bead occupancy, bead recovery, and cell-size compatibility constrain efficiency [Han et al. (2018)](https://doi.org/10.1016/j.cell.2018.02.001). |

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/seq-well.jpg" alt="The Seq-Well array confines RNA and barcoded beads in membrane-sealed wells." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 21.</strong> The Seq-Well array confines RNA and barcoded beads in membrane-sealed wells. <a href="https://www.nature.com/articles/nmeth.4179/figures/1">Gierahn et al. (2017), Fig. 1</a>.
    </figcaption>
</figure>

## 2.12 DNBelab C4

DNBelab C4 uses negative pressure to partition cells with barcoded RNA-capture beads in droplets. RNA undergoes reverse transcription after bead recovery, and the amplified cDNA is prepared for DNB sequencing. The portable droplet generator suits laboratories using that sequencing platform. Multiplets and losses during capture affect cell recovery, and the end-tag library provides limited isoform information. [Liu et al. (2019) preprint](https://doi.org/10.1101/818450), [Zhu et al. (2020)](https://doi.org/10.1016/j.immuni.2020.07.009).

The **2019 C4 preprint** and the peer-reviewed application describe the original system. For the later C Series v3.0 kit, MGI describes processing one to four samples per run on the TaiM 4 generator. The brochure gives separate sequencing allocations for cDNA, oligonucleotide and mixed libraries. [Liu et al. (2019) preprint](https://doi.org/10.1101/818450), [Zhu et al. (2020)](https://doi.org/10.1016/j.immuni.2020.07.009), [MGI v3.0 specifications, PDF pp. 2–3](https://global-mgitech.com/wp-content/uploads/2025/12/Brochure-EN-DNBelab-C-Series-High-throughput-Single-cell-RNA-Library-Preparation-Set-V3.0.pdf#page=2).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/c4-workflow.png" alt="DNBelab C4 workflow showing droplet barcoding, droplet breakage, microparticle recovery and pooled library preparation." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 22.</strong> DNBelab C4 uses negative pressure to generate droplets. RNA binds to barcoded microparticles in droplets. Filtration recovers the particles for reverse transcription and amplification. <a href="https://doi.org/10.1101/818450">Liu et al. (2019), bioRxiv preprint, version 1, Fig. 1a</a>. <a href="https://web.archive.org/web/20250723185752id_/https://www.biorxiv.org/content/biorxiv/early/2019/10/25/818450.full.pdf#page=11">Archived figure</a>. <a href="https://creativecommons.org/licenses/by-nd/4.0/">CC BY-ND 4.0</a>.
    </figcaption>
</figure>

## 2.13 Parse Evercode Whole Transcriptome v4

**Indexing chemistry.** In Evercode WT Penta 384 v4, oligo(dT) and random hexamer primers introduce a well-specific barcode during reverse transcription in fixed, permeabilized cells or nuclei. If specimens occupy separate wells at this stage, the first barcode retains their identity. Successive rounds of pooling, redistribution and ligation expand the barcode space. A sublibrary index completes the cell identifier. [Parse Biosciences, WT Penta 384 v4, p. 5](https://support.parsebiosciences.com/hc/en-us/article_attachments/48425279465492#page=5).

**Scale and limitations.** Parse specifies up to five million cells from up to 384 samples for the Penta 384 configuration. Fixation and transfer losses, barcode collisions and the sequencing budget determine how many informative profiles remain per specimen. This distinction matters when many conditions share one library. [Evercode v4 release](https://www.parsebiosciences.com/news/parse-biosciences-launches-evercode-whole-transcriptome-v4/), [Evercode workflow, p. 4](https://resources.parsebiosciences.com/hubfs/Marketing%20Assets%20%28External%20Files%29/Technical%20Brochures/Evercode%20WT%20Tech%20Brochure%20v4.pdf#page=4), [Elz et al. (2026)](https://pmc.ncbi.nlm.nih.gov/articles/PMC12770963/).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/parse-workflow.png" alt="Evercode assigns the specimen barcode during in-cell reverse transcription. Subsequent ligation rounds and a sublibrary index complete the cell identifier." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 23.</strong> Evercode assigns the specimen barcode during in-cell reverse transcription. Subsequent ligation rounds and a sublibrary index complete the cell identifier. <a href="https://resources.parsebiosciences.com/hubfs/Marketing%20Assets%20%28External%20Files%29/Technical%20Brochures/Evercode%20WT%20Tech%20Brochure%20v4.pdf#page=4">Parse Biosciences, Evercode WT v4 technical brochure, p. 4</a>.
    </figcaption>
</figure>

## 2.14 Scale Bio QuantumScale Single Cell RNA

**Principle.** Reverse transcription introduces a well barcode and a UMI into cDNA inside cells or nuclei. After pooling, the material is distributed across a plate containing microwells. Ligation attaches bead-specific barcodes, and PCR adds library indexes after a further pooling step. Combining the reverse-transcription and bead barcodes expands the number of cell identities without adding a separate reaction well for every cell. [10x Genomics, Quantum Barcoding workflow](https://www.10xgenomics.com/platforms/scalebio).

**Applications and limitations.** This plate-based 3′ assay suits large surveys of cell states. The manufacturer lists configurations from 168,000 to four million cells. These figures describe kit capacities. Estimating the number of rare cells available for a comparison also requires the recovery rate and the allocation of cells among specimens. [QuantumScale product specifications](https://www.10xgenomics.com/products/scalebio-quantumscale).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/scale-rt.png" alt="Reverse transcription supplies the first barcode." style="width: 31%; min-width: min(180px, 100%); max-width: 100%; height: auto; vertical-align: middle;" loading="lazy" />
    <img src="../99_Assets/images/single-cell-sequencing/scale-barcode.png" alt="Ligation adds a bead barcode in each microwell." style="width: 31%; min-width: min(180px, 100%); max-width: 100%; height: auto; vertical-align: middle;" loading="lazy" />
    <img src="../99_Assets/images/single-cell-sequencing/scale-pcr.png" alt="PCR adds library indexes." style="width: 31%; min-width: min(180px, 100%); max-width: 100%; height: auto; vertical-align: middle;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 24.</strong> QuantumScale indexing proceeds from well-specific reverse transcription to bead-barcode ligation and PCR indexing. <a href="https://www.10xgenomics.com/platforms/scalebio">10x Genomics, Quantum Barcoding workflow</a>.
    </figcaption>
</figure>

## 2.15 BD Rhapsody

Cells settle into cartridge microwells and lyse alongside capture beads. Bead-bound oligonucleotides associate captured mRNA with a cell label and molecular identifier. Beads can then be processed together. Whole Transcriptome Analysis (WTA) captures polyadenylated transcripts for gene counting. Targeted mRNA kits restrict amplification to a selected panel. Sample tags and compatible oligonucleotide-conjugated AbSeq antibodies can link donor identity and surface phenotype to the RNA profile. WTA suits discovery within a phenotyped population. A targeted assay concentrates reads on known markers but excludes genes outside the panel. Cartridge occupancy and bead recovery affect the number of usable profiles. [BD WTA protocol](https://www.bdbiosciences.com/content/dam/bdb/marketing-documents/resources-pdf-folder/protocol-rhapsody-wta-sample-tag.pdf), [BD assay documentation](https://www.bdbiosciences.com/en-be/products/software/rhapsody-sequence-analysis-pipeline), [De Simone et al. (2025)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11754665/).

**WTA Next.** The BD OMICS-One protocol uses random priming and extension on bead-bound cDNA. The extension products are released, amplified and indexed. Random priming at this stage acts on cDNA already captured by the bead. It does not imply that all non-polyadenylated RNA was captured from the cell. [BD, WTA Next library schematic, p. 8](https://www.bdbiosciences.com/content/dam/bdb/marketing-documents/resources-pdf-folder/atac-wta-smk-library-preparation-protocol.pdf#page=8).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/bd-workflow.png" alt="Rhapsody pairs a cell and a bead in a microwell. After lysis, the mRNA-bearing beads are retrieved for pooled cDNA synthesis." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 25.</strong> Rhapsody pairs a cell and a bead in a microwell. After lysis, the mRNA-bearing beads are retrieved for pooled cDNA synthesis. <a href="https://scomix.bd.com/hc/en-us/article_attachments/360055634931#page=3">BD Rhapsody system overview, Fig. 1</a>.
    </figcaption>
</figure>

## 2.16 Singleron GEXSCOPE

The SCOPE chip pairs cells with barcoding beads in microwells. Singleron offers standard- and high-density chips and a custom large-well format. The latter can accommodate larger cells at a lower nominal capture capacity. This makes well geometry a biological sampling decision when specimens contain a wide range of cell sizes. [GEXSCOPE kit specifications](https://singleron.bio/products/gexscope-single-cell/).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/gex-workflow.png" alt="The SCOPE chip partitions cells for lysis and barcoding before cDNA amplification and library construction." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 26.</strong> The SCOPE chip partitions cells for lysis and barcoding before cDNA amplification and library construction. <a href="https://singleron.bio/wp-content/uploads/2024/02/165039lt.pdf#page=1">Singleron GEXSCOPE product profile, Fig. 3</a>.
    </figcaption>
</figure>

## 2.17 PIP-seq and Illumina Single Cell 3′ RNA Prep

Clark and colleagues named the original method **PIP-seq**. Illumina uses **PIPseq** for its commercial chemistry. Mixing barcoded particles, a cell or nucleus suspension, and oil generates particle-templated instant partitions. RNA released in a partition is captured on its bead, preserving cellular identity through pooled library preparation. The Illumina T100 guide specifies up to 100,000 cells or nuclei per reaction. Read 1 contains barcode information, and Read 2 supplies the gene-expression sequence. The workflow dispenses with a dedicated microfluidic controller but still requires compatible mixing equipment. [Illumina T100 guide, introduction](https://support-docs.illumina.com/LP/PIPseqT100/200063184_01-illumina-single-cell-rna-t100.pdf#page=5).

In the Fluent PIPseq V chemistry evaluated by Elz and colleagues, fragmentation sites in cDNA provide intrinsic molecular identifiers. This differs from labeling each transcript with a random UMI during reverse transcription. The distinction matters when comparing molecule counts across kit generations. [Clark et al. (2023)](https://doi.org/10.1038/s41587-023-01685-z), [Elz et al. (2026)](https://pmc.ncbi.nlm.nih.gov/articles/PMC12770963/).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/pip-seq.png" alt="PIP-seq uses vortexing to form particle-templated droplets. RNA binds the particle during lysis and undergoes reverse transcription after oil removal (panels a–d)." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 27.</strong> PIP-seq uses vortexing to form particle-templated droplets. RNA binds the particle during lysis and undergoes reverse transcription after oil removal (panels a–d). <a href="https://www.nature.com/articles/s41587-023-01685-z/figures/1">Clark et al. (2023), Fig. 1</a>.
    </figcaption>
</figure>

## 2.18 DroNc-seq and single-nucleus RNA-seq

Single-nucleus RNA sequencing (snRNA-seq) can use several indexing chemistries. DroNc-seq adapted droplet capture to isolated nuclei, including those from archived mouse and human brain. Nuclei retain nascent transcripts and exclude most cytoplasmic RNA. This makes the choice of counting exons alone or including intronic reads particularly consequential. [Habib et al. (2017)](https://doi.org/10.1038/nmeth.4407).

In a matched comparison of neuronal populations from mouse visual cortex, Bakken and colleagues detected about 11,000 genes per whole cell and 7,000 per nucleus. Including intronic reads helped resolve closely related neuronal types in the nuclear data. These estimates reflect the tissue, depth and counting strategy of that study. [Bakken et al. (2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6306246/).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/dronc-seq.jpg" alt="DroNc-seq adapts droplet capture to nuclear RNA, including nuclei isolated from archived tissue." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 28.</strong> DroNc-seq adapts droplet capture to nuclear RNA, including nuclei isolated from archived tissue. <a href="https://www.nature.com/articles/nmeth.4407/figures/1">Habib et al. (2017), Fig. 1</a>.
    </figcaption>
</figure>

## 2.19 MATQ-seq, RamDA-seq, VASA-seq and TotalX

| Method | Principle | Advantages | Limitations |
| --- | --- | --- | --- |
| MATQ-seq | Multiple primer-annealing reactions, first-strand cDNA dC tailing, and molecular tagging | Sensitive profiling of poly(A) and non-poly(A) transcripts | Laborious chemistry and limited scale compared with droplet counting [Sheng et al. (2017)](https://doi.org/10.1038/nmeth.4145). |
| RamDA-seq | Random displacement amplification during reverse transcription with oligo(dT) and not-so-random primers | Broad coverage of poly(A) and non-poly(A) RNA, including enhancer RNA | Original implementation lacks UMIs and strand specificity and requires deeper sequencing [Hayashi et al. (2018)](https://doi.org/10.1038/s41467-018-02866-0). |
| VASA-seq | RNA fragmentation, end repair, polyadenylation, barcoded reverse transcription, IVT, and rRNA depletion | Strand-specific total-RNA coverage in plate or droplet formats | Fragment counts can exceed transcript counts. Ribosomal RNA depletion adds complexity [Salmén et al. (2022)](https://doi.org/10.1038/s41587-022-01361-8). |

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/matq.jpg" alt="Multiple annealing steps and terminal transferase tailing in MATQ-seq." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 29.</strong> Panel a shows how MATQ-seq uses successive priming reactions and poly(C) tailing to recover RNA with and without a poly(A) tail. <a href="https://www.nature.com/articles/nmeth.4145/figures/1">Sheng et al. (2017), Fig. 1</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/ramda.jpg" alt="Strand displacement during reverse transcription in RamDA-seq." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 30.</strong> RamDA-seq amplifies cDNA during reverse transcription. The use of two primer classes extends coverage to non-polyadenylated RNA. <a href="https://www.nature.com/articles/s41467-018-02866-0/figures/1">Hayashi et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/vasa-seq.png" alt="VASA-seq fragments and tails RNA before barcoding, enabling capture of transcripts that lacked a native poly(A) tail." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 31.</strong> VASA-seq fragments and tails RNA before barcoding, enabling capture of transcripts that lacked a native poly(A) tail. <a href="https://www.nature.com/articles/s41587-022-01361-8/figures/1">Salmén et al. (2022), Fig. 1</a>.
    </figcaption>
</figure>

**TotalX.** Enzymatic polyadenylation and capping inside droplets extend the Chromium 3′ v3.1 workflow to transcripts that lack native poly(A) tails. After cDNA preamplification, Cas9 selectively depletes products derived from ribosomal RNA. This makes coding and noncoding RNA accessible in the same experiment. Because the library represents a wider range of molecules, two libraries sequenced to the same depth may differ in the number of reads available for mRNA quantification. [Isakova et al. (2026)](https://doi.org/10.1038/s41587-026-03068-6).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/totalx.png" alt="The TotalX workflow extends droplet capture to noncoding RNA and depletes abundant ribosomal cDNA." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 32.</strong> The TotalX workflow extends droplet capture to noncoding RNA and depletes abundant ribosomal cDNA. <a href="https://www.nature.com/articles/s41587-026-03068-6/figures/1">Isakova et al. (2026), Fig. 1</a>.
    </figcaption>
</figure>

## 2.20 C1 CAGE

C1 CAGE combines random priming and template switching in microfluidic chambers to map capped transcript ends in individual cells. It resolves transcription start sites and supports studies of promoter and enhancer activity. The number of chambers limits throughput, and interpretation requires mapping reads to transcription initiation sites. [Kouno et al. (2019)](https://doi.org/10.1038/s41467-018-08126-5).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/c1-cage.png" alt="Panel a follows random priming and template switching in C1 CAGE through the generation of 5′ tags." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 33.</strong> Panel a follows random priming and template switching in C1 CAGE through the generation of 5′ tags. <a href="https://www.nature.com/articles/s41467-018-08126-5/figures/1">Kouno et al. (2019), Fig. 1</a>.
    </figcaption>
</figure>

## 2.21 MAS-ISO-seq, PacBio Kinnex and Oxford Nanopore sequencing

**PacBio.** MAS-ISO-seq concatenates barcoded cDNAs into arrays so that one long read can contain several transcripts. Computational segmentation restores the individual sequences. The commercial Kinnex single-cell RNA kit uses amplified cDNA from compatible Chromium assays **before fragmentation** for short-read sequencing. This preserves the connection between distant splice junctions and a cell barcode. [Al’Khafaji et al. (2023)](https://doi.org/10.1038/s41587-023-01815-7), [PacBio Kinnex guide](https://www.pacb.com/wp-content/uploads/Procedure-checklist-Preparing-Kinnex-libraries-using-Kinnex-single-cell-RNA-kit.pdf).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/mas-iso-seq.png" alt="MAS-ISO-seq concatenates barcoded cDNAs for long-read sequencing and then separates the constituent transcript sequences computationally." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 34.</strong> MAS-ISO-seq concatenates barcoded cDNAs for long-read sequencing and then separates the constituent transcript sequences computationally. <a href="https://www.nature.com/articles/s41587-023-01815-7/figures/1">Al’Khafaji et al. (2023), Fig. 1</a>.
    </figcaption>
</figure>

**Oxford Nanopore.** ScNaUmi-seq demonstrated how to recover cell barcodes and UMIs from nanopore reads of single-cell cDNA. The Oxford Nanopore workflow for Chromium GEM-X 3′ v4 and 5′ v3 ligates sequencing adapters to amplified cDNA. The EPI2ME wf-single-cell workflow assigns reads to cells and produces gene and transcript counts. [Lebrigand et al. (2020)](https://doi.org/10.1038/s41467-020-17800-6), [Oxford Nanopore GEM-X comparison](https://nanoporetech.com/document/requirements/10x-genomics-single-cell-sequencing-with-oxford-nanopore-technologies-gem-x-chemistry-compatibility-and-short-read-comparison), [EPI2ME workflow](https://epi2me.nanoporetech.com/workflows/wf-single-cell/).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/ont-gem-x.svg" alt="Chromium cDNA amplicons enter nanopore library preparation, sequencing and single-cell analysis." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 35.</strong> The nanopore workflow uses cDNA that already carries cell and molecular barcodes from the upstream Chromium assay. <a href="https://nanoporetech.com/document/requirements/10x-genomics-single-cell-sequencing-with-oxford-nanopore-technologies-gem-x-chemistry-compatibility-and-short-read-comparison">Oxford Nanopore Technologies, Fig. 1</a>.
    </figcaption>
</figure>

**Evidence for an isoform.** A read spanning two distant splice junctions places them on one cDNA. Assigning that structure to a cell also requires a recoverable barcode. Counting independent molecules requires a reliable UMI. Even a read that spans the entire cDNA may represent an incomplete RNA copy if reverse transcription terminated early. [Lebrigand et al. (2020)](https://doi.org/10.1038/s41467-020-17800-6), [Al’Khafaji et al. (2023)](https://doi.org/10.1038/s41587-023-01815-7).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/scnanumi.png" alt="Barcode and UMI recovery from long nanopore cDNA reads in ScNaUmi-seq." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 36.</strong> ScNaUmi-seq evaluates barcode assignment and molecular identification separately. Each filtering step changes the denominator for the next. <a href="https://www.nature.com/articles/s41467-020-17800-6/figures/1">Lebrigand et al. (2020), Fig. 1</a>.
    </figcaption>
</figure>

## 2.22 CITE-seq, REAP-seq and ECCITE-seq

**Original CITE-seq workflow.** [Stoeckius et al. (2017)](https://doi.org/10.1038/nmeth.4380).

1. Stain cells with antibodies conjugated to DNA oligonucleotides identifying each antibody target.
2. Wash away unbound antibodies and partition cells for RNA-seq.
3. Capture both polyadenylated cellular RNA and poly(A)-tailed antibody oligonucleotides using barcoded oligo(dT) beads.
4. Amplify and separate gene-expression and antibody-derived tag (ADT) libraries by size/targeted amplification.
5. Sequence both libraries and link measurements through the cell barcode.

**Advantages.** DNA tags expand the number of surface proteins that can be measured alongside RNA beyond the number of optical channels available in a conventional fluorescence panel. [Stoeckius et al. (2017)](https://doi.org/10.1038/nmeth.4380).

**Limitations.** ADT counts estimate the relative abundance of antibody-associated tags. Antibody affinity, nonspecific binding, ambient tags, and epitope accessibility affect signal. The original assay measured a predefined panel of cell-surface epitopes. [Stoeckius et al. (2017)](https://doi.org/10.1038/nmeth.4380).

**Capture chemistry.** Antibody tags must match the bead oligonucleotides. For example, TotalSeq-B binds Capture Sequence 1 in Universal 3′ v3.1 and v4, whereas TotalSeq-C matches the template-switching oligonucleotide in Universal 5′. Compatible Flex protein assays use TotalSeq-C with Barcode Oligo Capture. These distinctions affect which tags can be measured alongside RNA. [10x Genomics, TotalSeq compatibility](https://kb.10xgenomics.com/s/article/360019665352-What-is-the-difference-between-TotalSeq-A-B-and-C).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/cite-seq.jpg" alt="CITE-seq recovers RNA and antibody-derived tags from the same cells." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 37.</strong> CITE-seq recovers RNA and antibody-derived tags from the same cells. <a href="https://www.nature.com/articles/nmeth.4380/figures/1">Stoeckius et al. (2017), Fig. 1</a>.
    </figcaption>
</figure>

| Method | Joint readout and principle | Advantages | Limitations |
| --- | --- | --- | --- |
| REAP-seq | DNA-barcoded antibodies and RNA libraries supply paired protein/transcript measurements | Multiplexed phenotyping | Antibody-panel and binding-specificity limitations [Peterson et al. (2017)](https://doi.org/10.1038/nbt.3973). |
| ECCITE-seq | Extends 5′ sequencing to protein/sample tags, clonotypes, and directly captured guide RNAs | Connects perturbations or clonotypes with cellular phenotype | Several library types and capture efficiencies require coordination [Mimitou et al. (2019)](https://doi.org/10.1038/s41592-019-0392-0). |

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/eccite-seq.png" alt="ECCITE-seq links multiple libraries by cell barcode, including the transcriptome, antibody tags and guide RNA." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 38.</strong> ECCITE-seq links multiple libraries by cell barcode, including the transcriptome, antibody tags and guide RNA. <a href="https://www.nature.com/articles/s41592-019-0392-0/figures/1">Mimitou et al. (2019), Fig. 1</a>.
    </figcaption>
</figure>

# 3. Single-cell epigenome sequencing

The regulatory question determines the appropriate assay. Accessibility identifies candidate regulatory elements, antibody-targeted profiling localizes a specified chromatin mark, and methylome sequencing resolves modified cytosines. The assays differ both in their unit of evidence and in the meaning of missing data. [Buenrostro et al. (2015)](https://doi.org/10.1038/nature14590), [Kaya-Okur et al. (2019)](https://doi.org/10.1038/s41467-019-09982-5), [Smallwood et al. (2014)](https://doi.org/10.1038/nmeth.3035).

| Biological question | Informative observation | Principal interpretive limit |
| --- | --- | --- |
| Which elements become accessible in a lineage? | Independent ATAC fragments accumulating at the same genomic region across cells | Sparse insertion counts and sequence preference complicate single-locus comparisons. [Buenrostro et al. (2015)](https://doi.org/10.1038/nature14590), [De Rop et al., ATAC benchmark](https://doi.org/10.1038/s41587-023-01881-x). |
| Which genes are associated with those elements? | Accessibility and nuclear RNA counts from the same barcoded nucleus | Co-variation can reflect a shared cell state. Functional enhancer assignment requires additional evidence. [Ma et al. (2020)](https://doi.org/10.1016/j.cell.2020.09.056), [GEM-X Epi Multiome guide](https://www.10xgenomics.com/support/instruments/chromium-x-series/gem-x-epi-multiome-user-guide). |
| Which cells carry a particular histone modification? | Enrichment of antibody-directed fragments near a locus or across a domain | Target abundance, antibody performance and background determine sensitivity. [Kaya-Okur et al. (2019)](https://doi.org/10.1038/s41467-019-09982-5). |
| Does a regulatory region differ in methylation between cell types? | Modified calls among covered cytosines, aggregated over a defined region | A site without coverage contributes no methylation call. [Smallwood et al. (2014)](https://doi.org/10.1038/nmeth.3035), [Luo et al. (2018)](https://doi.org/10.1038/s41467-018-06355-2). |

## 3.1 Single-cell ATAC-seq and dscNanoATAC

**Principle.** The assay for transposase-accessible chromatin using sequencing (ATAC-seq) uses adapter-loaded Tn5 to cut and tag accessible DNA. Nucleosomes protect DNA and produce characteristic fragment-length patterns. An accessible region can contain several candidate binding sites, and accessibility alone cannot establish transcription-factor occupancy. [Buenrostro et al. (2015)](https://doi.org/10.1038/nature14590).

**Droplet workflow.** [Satpathy et al. (2019)](https://doi.org/10.1038/s41587-019-0206-z).

1. Isolate nuclei and maintain their integrity while exposing chromatin to Tn5.
2. Tagment accessible DNA in bulk, retaining fragments within nuclei until cellular indexing.
3. Partition transposed nuclei with barcoded gel beads and attach a cell barcode to fragments through extension/amplification reactions.
4. Break the emulsion, complete indexed libraries, and sequence both ends of genomic fragments.

**Combinatorial alternative.** In sci-ATAC-seq, indexed transposition supplies an initial barcode. Nuclei are pooled and redistributed for a second indexing step. Cells are distinguished by barcode combinations. [Cusanovich et al. (2015)](https://doi.org/10.1126/science.aab1601).

**Reading an ATAC library.** In the 2019 droplet implementation, a 16 nt cell barcode assigns each genomic fragment to a partition. Paired-end mapping supplies two genomic coordinates. A count matrix records the number of distinct fragments overlapping each peak in each cell. An empty entry can reflect either a closed region or a failure to sample an accessible copy. [Satpathy et al. (2019)](https://doi.org/10.1038/s41587-019-0206-z).

**Advantages.** Scalable regulatory-element profiling with direct genomic localization and compatibility with isolated nuclei.

**Limitations.** Each locus has few genomic copies, so per-cell accessibility is sparse. Tn5 sequence preference, mitochondrial fragments, damaged nuclei, and multiplets affect results. Failure to observe a fragment does not prove that a locus is inaccessible. [Buenrostro et al. (2015)](https://doi.org/10.1038/nature14590), [Satpathy et al. (2019)](https://doi.org/10.1038/s41587-019-0206-z).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/droplet-atac.png" alt="Droplet scATAC-seq indexes transposed chromatin fragments from individual nuclei." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 39.</strong> Droplet scATAC-seq indexes transposed chromatin fragments from individual nuclei. <a href="https://www.nature.com/articles/s41587-019-0206-z/figures/1">Satpathy et al. (2019), Fig. 1</a>.
    </figcaption>
</figure>

**Commercial implementation.** Chromium Next GEM Single Cell ATAC v2 generates a standalone accessibility library. This design suits an atlas of cell-type-specific peaks. Enrichment of a shared sequence motif may implicate a transcription-factor family without identifying which member binds the site. [10x Genomics, CG000496 Rev C, p. 23](https://cdn.10xgenomics.com/image/upload/v1728078402/support-documents/CG000496_Chromium_NextGEM_SingleCell_ATAC_ReagentKits_v2_UserGuide_RevC.pdf.pdf#page=23), [Chromium ATAC v2 guide](https://www.10xgenomics.com/support/epi-atac/documentation/steps/library-prep/chromium-single-cell-atac-reagent-kits-user-guide-v-2-chemistry), [Satpathy et al. (2019)](https://doi.org/10.1038/s41587-019-0206-z).

**Quality and comparability.** The number of unique nuclear fragments reflects library complexity. Transcription start site (TSS) enrichment compares insertion density near annotated starts with flanking background. The fraction of reads in peaks (FRiP) depends on the peak set as well as the sample. De Rop and colleagues compared eight protocols in 47 PBMC experiments. Comparisons across protocols require a common depth, consistent filtering and a shared peak definition. [De Rop et al. (2024)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11180611/).

**Long-read accessibility profiling.** Lu and colleagues combined droplet indexing with nanopore sequencing in dscNanoATAC. A long fragment can span a heterozygous variant and an informative regulatory region, enabling allele-specific analysis when the read maps uniquely. Their companion assay, dscNanoCUT, applies long-read sequencing to antibody-directed histone profiling. The authors reported approximately 5,000 cells per experiment. The number of usable allele-specific observations depends on coverage of informative variants. [Lu et al. (2026)](https://doi.org/10.1038/s41421-026-00928-y).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/dscnanoatac.png" alt="The dscNanoATAC design connects droplet indexing to nanopore sequencing of accessible chromatin." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 40.</strong> The dscNanoATAC design connects droplet indexing to nanopore sequencing of accessible chromatin. <a href="https://www.nature.com/articles/s41421-026-00928-y/figures/1">Lu et al. (2026), Fig. 1</a>.
    </figcaption>
</figure>

## 3.2 Whole-genome DNA methylation profiling with scBS-seq, snmC-seq and Scale Bio

**Bisulfite sequencing.** Bisulfite converts unmodified cytosine to uracil, which is read as thymine after amplification. Both 5-methylcytosine (5mC) and 5-hydroxymethylcytosine (5hmC) are read as cytosine. In scBS-seq, conversion precedes random-primed adapter synthesis so that DNA fragmented during conversion can still enter the library. [Smallwood et al. (2014)](https://doi.org/10.1038/nmeth.3035).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/scbs.jpg" alt="Post-bisulfite random priming and extension in the scBS-seq workflow." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 41.</strong> In scBS-seq, adapter incorporation follows bisulfite treatment. The distribution of CpG coverage across cells illustrates the difference between genomic breadth and single-base resolution. <a href="https://www.nature.com/articles/nmeth.3035/figures/1">Smallwood et al. (2014), Fig. 1</a>.
    </figcaption>
</figure>

**Coverage and interpretation.** In the original mouse study, scBS-seq recovered a mean of **3.7 million CpGs per cell (17.7%)**. With additional sequencing of oocyte libraries, the maximum reached **10.1 million CpGs (48.4%)**. These percentages describe the fraction of genomic CpGs observed. For a region, the methylation estimate is the fraction of covered calls that retain cytosine. Uncovered sites contribute to neither the numerator nor the denominator. [Smallwood et al. (2014)](https://pmc.ncbi.nlm.nih.gov/articles/PMC4117646/).

**Single-nucleus methylomes.** The snmC-seq family adapts post-bisulfite library construction to isolated nuclei. These assays can recover both CpG and non-CpG methylation, which has been useful for resolving neuronal populations. Changes to random priming and library preparation in snmC-seq2 improve mapping and library complexity. Bisulfite damage and uneven genomic coverage still limit comparisons at individual loci. [Luo et al. (2017)](https://doi.org/10.1126/science.aan3351), [Luo et al. (2018)](https://doi.org/10.1038/s41467-018-06355-2).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/snmc2.png" alt="The schematic highlights modifications to the original single-nucleus methylome strategy." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 42.</strong> Panel a locates the changes to random priming and library construction introduced in snmC-seq2. <a href="https://www.nature.com/articles/s41467-018-06355-2/figures/1">Luo et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

**Commercial implementation.** The Scale Bio Single Cell Methylation Kit uses fixed, nucleosome-depleted nuclei. Indexed transposition supplies the first label. After pooling and redistribution, bisulfite conversion records cytosine modification and PCR supplies a second index. Here Tn5 introduces a barcode into genomic DNA after nucleosome depletion. Interpreting these fragments as ATAC peaks would therefore misidentify the biological signal. Whole-genome libraries suit discovery of differentially methylated regions. Optional hybrid capture concentrates reads on selected intervals when repeated observation of those intervals across cells matters more than genomic breadth. [Scale Bio methylation workflow](https://www.10xgenomics.com/products/scale/single-cell-methylation-kit).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/scale-methylation.png" alt="Scale Bio workflow from nuclear indexing through bisulfite conversion and sequencing" style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 43.</strong> Scale Bio introduces the first index before pooling. Redistribution and a second index identify the source nucleus after bisulfite conversion. <a href="https://www.10xgenomics.com/products/scale/single-cell-methylation-kit">10x Genomics, Scale Bio Single Cell Methylation Kit</a>.
    </figcaption>
</figure>

## 3.3 Msc-RRBS and SIMPLE-seq

**Reduced representation.** Multiplexed single-cell reduced representation bisulfite sequencing (Msc-RRBS) uses MspI digestion, end repair and ligation of indexed adapters in individual wells before bisulfite conversion. Restricting the library to a reproducible subset of fragments concentrates reads in CpG-rich regions. This design favors comparisons across cells at recurrently covered loci. Regions poorly represented by the restriction fragments remain difficult to assess. [Liu et al. (2026)](https://doi.org/10.1038/s41596-026-01452-9).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/msc-rrbs.png" alt="MspI digestion, end repair, indexing and bisulfite conversion in Msc-RRBS." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 44.</strong> Msc-RRBS selects restriction fragments before conversion. The workflow also shows the quality checks that precede estimation of methylation at covered CpGs. <a href="https://www.nature.com/articles/s41596-026-01452-9/figures/1">Liu et al. (2026), Fig. 1</a>.
    </figcaption>
</figure>

**Distinguishing 5mC from 5hmC.** SIMPLE-seq uses combinatorial indexing of nucleosome-depleted nuclei followed by sequential chemical labeling and recording of the two modifications. The resulting sequence changes identify 5mC and 5hmC separately at covered bases. This is particularly informative when hydroxymethylation changes while the combined modified-cytosine signal remains similar. Recovery of both modifications depends on labeling efficiency and coverage. [Bai et al. (2025)](https://doi.org/10.1038/s41587-024-02148-9).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/simple-seq.png" alt="SIMPLE-seq labels two cytosine modifications sequentially after nuclear indexing." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 45.</strong> Panel a shows how SIMPLE-seq records the two modification states separately while retaining the nuclear barcode. <a href="https://www.nature.com/articles/s41587-024-02148-9/figures/1">Bai et al. (2025), Fig. 1</a>.
    </figcaption>
</figure>

## 3.4 Single-cell CUT&Tag and OneCell CUT&Tag

**Principle and workflow.** In cleavage under targets and tagmentation (CUT&Tag), an antibody binds a chromatin protein or histone modification in permeabilized cells. The antibody complex recruits protein A–Tn5. Magnesium activates the tethered transposase, which inserts adapters near the target. In the original single-cell implementation, transposition was followed by dispensing individual cells into nanowells and indexed PCR. [Kaya-Okur et al. (2019)](https://doi.org/10.1038/s41467-019-09982-5).

**Advantages.** Target-enriched libraries provide efficient profiling of selected chromatin features with small inputs.

**Limitations.** Signal depends on antibody specificity, epitope accessibility, target abundance, and background tagmentation. Each antibody generally assays a single feature. Multiplexed variants require a way to distinguish the fragments generated by different antibodies. [Kaya-Okur et al. (2019)](https://doi.org/10.1038/s41467-019-09982-5).

**Application and commercial options.** Antibody selection defines the biological comparison. An assay directed against H3K27me3 interrogates Polycomb-associated repressive domains, while H3K4me3 is informative at active promoters. Epigenome Technologies documents third-party scCUT&Tag kits for Chromium, Rhapsody and PIPseq partitioning. Its workflow diagram distinguishes target-directed tagmentation from the subsequent platform-specific indexing. Selecting a capture platform does not establish the performance of a particular antibody. Fragment enrichment over expected loci and the distribution of background should be evaluated for each target. [Kaya-Okur et al. (2019)](https://doi.org/10.1038/s41467-019-09982-5), [scCUT&Tag kit specifications](https://www.epigenome.info/products/scCut-n-tag.html).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/commercial-cut-tag.svg" alt="Commercial scCUT&amp;Tag workflow with platform-specific indexing" style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 46.</strong> Single-cell CUT&amp;Tag workflow. Antibody-directed tagmentation establishes target specificity before the fragments are assigned to a cellular barcode. <a href="https://www.epigenome.info/products/scCut-n-tag.html">Epigenome Technologies, figure and platform specifications</a>.
    </figcaption>
</figure>

**OneCell CUT&Tag** (2026) combines targeted chromatin profiling, transcriptomes and surface-marker quantification, with inputs down to an individual cell in the published study. It is particularly relevant to rare, selected populations for which pooling cells into computational aggregates would obscure heterogeneity. The choice of antibody still determines the chromatin feature available for interpretation. [Schwager et al. (2026)](https://doi.org/10.1038/s41587-026-03259-1).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/onecell-cuttag.png" alt="OneCell CUT&amp;Tag pairs target-directed chromatin profiling with RNA and surface-marker measurements." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 47.</strong> OneCell CUT&amp;Tag pairs target-directed chromatin profiling with RNA and surface-marker measurements. <a href="https://www.nature.com/articles/s41587-026-03259-1/figures/1">Schwager et al. (2026), Fig. 1</a>.
    </figcaption>
</figure>

## 3.5 Paired-Tag and Droplet Paired-Tag

**Paired-Tag** links an antibody-selected chromatin feature to nuclear RNA. Antibody-directed tagmentation tags DNA near a chosen histone modification. Reverse transcription produces cDNA, and successive rounds of indexing associate both molecular fractions with the same nucleus. This design can reveal which transcriptional states coincide with a specific histone mark. A different antibody is required to interrogate a different mark in the original assay. [Zhu et al. (2021)](https://doi.org/10.1038/s41592-021-01060-3).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/paired-tag.png" alt="Paired-Tag assigns combinatorial indexes to tagmented DNA and RNA-derived cDNA." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 48.</strong> Paired-Tag combines target-directed chromatin profiling and transcriptional measurements. The brain data illustrate how RNA-defined populations can be compared across individual histone marks. <a href="https://www.nature.com/articles/s41592-021-01060-3/figures/1">Zhu et al. (2021), Fig. 1</a>.
    </figcaption>
</figure>

**Droplet Paired-Tag** uses droplet partitioning for cellular indexing after target-directed tagmentation. Epigenome Technologies supplies compatible third-party reagents for Chromium. An H3K27ac experiment tests whether a locus carries that histone modification in cells expressing a particular transcript. A conventional ATAC–RNA assay addresses whether the locus is accessible in those cells. Antibody specificity and recovery of nuclear RNA constrain the first comparison. [Xie et al. (2023)](https://doi.org/10.1038/s41594-023-01060-1), [Epigenome Technologies, Paired-Tag kits](https://www.epigenome.info/products/paired-tag.html).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/droplet-paired-tag.png" alt="Droplet Paired-Tag links transcripts to histone-associated DNA." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 49.</strong> In Droplet Paired-Tag, a droplet barcode connects the two libraries derived from a nucleus. Panel a shows where target selection precedes droplet capture. <a href="https://www.nature.com/articles/s41594-023-01060-1/figures/1">Xie et al. (2023), Fig. 1</a>.
    </figcaption>
</figure>

## 3.6 GEM-X Epi Multiome, BD Rhapsody ATAC–WTA and SHARE-seq

**GEM-X Epi Multiome.** Transposition labels accessible DNA while the nucleus retains its RNA. After droplet partitioning, distinct bead oligonucleotides support DNA indexing and reverse transcription. These reactions yield separate ATAC and nuclear gene-expression libraries from a common partition. [10x Genomics, CG001689](https://www.10xgenomics.com/support/instruments/chromium-x-series/gem-x-epi-multiome-user-guide).

**Pairing the libraries.** The two raw barcode sequences on a Multiome bead differ. Cell Ranger ARC corrects the ATAC barcode and translates it to the associated gene-expression barcode. In the ATAC BAM file, the CB tag contains the translated sequence. Matching unprocessed barcode strings directly can therefore lose valid pairs. [Cell Ranger ARC, barcode translation](https://www.10xgenomics.com/support/software/cell-ranger-arc/latest/analysis/atac-barcoded-bam).

**Interpretation.** Same-nucleus pairing allows a direct comparison of accessibility and transcription within a cell type. Integrating separate RNA and ATAC experiments can align similar populations, but the two measurements then come from different cells. In either design, correlation between a candidate enhancer and gene expression is insufficient to establish causality. [Ma et al. (2020)](https://doi.org/10.1016/j.cell.2020.09.056), [Vandereyken et al. (2023)](https://doi.org/10.1038/s41576-023-00580-2).

**SHARE-seq workflow.** Fixed cells or nuclei undergo chromatin transposition and RNA reverse transcription, followed by shared split–pool barcoding of DNA and cDNA. The assay separates the two molecular fractions to construct accessibility and RNA libraries. It provides scalable same-cell measurements without droplet capture, but fixation, transfer losses, combinatorial collisions, and uneven modality recovery remain constraints. [Ma et al. (2020)](https://doi.org/10.1016/j.cell.2020.09.056).

**BD Rhapsody ATAC–WTA.** In the microwell workflow, splint-mediated ligation captures transposed DNA and reverse transcription captures nuclear RNA. The two fractions yield separate accessibility and whole-transcriptome libraries. The WTA Next protocol also describes how a third library retains sample tags. For either platform, the fraction of nuclei that pass quality checks in both modalities is more informative than separate medians for RNA UMIs and ATAC fragments. [GEM-X Epi Multiome guide](https://www.10xgenomics.com/support/instruments/chromium-x-series/gem-x-epi-multiome-user-guide), [BD, ATAC–WTA Next and Sample Tag, 23-25007(02)](https://www.bdbiosciences.com/content/dam/bdb/marketing-documents/resources-pdf-folder/atac-wta-smk-library-preparation-protocol.pdf#page=6), [BD, splint bead workflow, p. 19](https://www.bdbiosciences.com/content/dam/bdb/marketing-documents/resources-pdf-folder/atac-wta-library-preparation-protocol.pdf#page=19).

**Sequencing allocation.** The following figures are manufacturer specifications for the indicated products. The two libraries in a Multiome experiment require separate sequencing budgets.

| Commercial assay | Nominal capacity per sample | RNA read pairs per nucleus | ATAC read pairs per nucleus |
| --- | ---: | ---: | ---: |
| [Chromium Single Cell ATAC v2](https://www.10xgenomics.com/products/epi-atac) | Up to 10,000 nuclei | No RNA library | 25,000 |
| [GEM-X Epi Multiome](https://www.10xgenomics.com/products/epi-multiome) | Up to 20,000 nuclei | 20,000 | 25,000 |

For example, at the stated depths, 10,000 Multiome nuclei require 200 million RNA read pairs and 250 million ATAC read pairs. The number of unique molecules or fragments recovered at that depth depends on library complexity. [10x Genomics, sequencing requirements](https://www.10xgenomics.com/products/epi-multiome), [De Rop et al. (2024)](https://doi.org/10.1038/s41587-023-01881-x).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/mo-workflow.png" alt="Distinct bead primers attach the same GEM identity to transposed DNA and RNA-derived cDNA." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 50.</strong> Distinct bead primers attach the same GEM identity to transposed DNA and RNA-derived cDNA. <a href="https://cdn.10xgenomics.com/image/upload/q_auto/v1781123287/support-documents/CG001689_GEMX_Epi_Multiome_UserGuide--Rev_C.pdf#page=21">10x Genomics, CG001689 Rev C, p. 21</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/share-seq.jpg" alt="SHARE-seq uses shared split–pool barcodes for chromatin fragments and RNA-derived cDNA." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 51.</strong> SHARE-seq uses shared split–pool barcodes for chromatin fragments and RNA-derived cDNA. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC7669735/#F1">Ma et al. (2020), Fig. 1</a>.
    </figcaption>
</figure>

## 3.7 Joint epigenomic assays including scNMT-seq and TEA-seq

| Method | Joint readout and principle | Advantages | Limitations |
| --- | --- | --- | --- |
| scNMT-seq | GpC methyltransferase marks accessible DNA. RNA capture and bisulfite sequencing jointly measure transcription, endogenous CpG methylation, and accessibility-associated GpC methylation | Three linked molecular layers without treating ATAC as a methylation assay | Sparse coverage, overlapping cytosine contexts, and complex preparation [Clark et al. (2018)](https://doi.org/10.1038/s41467-018-03149-4). |
| sci-CAR | Combinatorial indexing jointly labels reverse-transcribed RNA and Tn5-tagged accessible DNA | Scalable two-modality measurements | Low per-cell coverage and barcode collisions [Cao et al. (2018)](https://doi.org/10.1126/science.aau0730). |
| SNARE-seq | Droplets co-capture RNA and tagmented DNA using compatible capture/splint oligonucleotides | Shared barcodes link RNA and accessibility at scale | Efficient recovery of both molecule classes is technically demanding [Chen et al. (2019)](https://doi.org/10.1038/s41587-019-0290-0). |
| TEA-seq | Permeabilized-cell workflow jointly captures transcripts, surface epitopes, and accessible chromatin | Three modalities retain a common cell identity | Permeabilization must preserve RNA, chromatin, and surface-associated tags [Swanson et al. (2021)](https://doi.org/10.7554/eLife.63632). |
| ASAP-seq / DOGMA-seq | ASAP-seq pairs accessibility and antibody tags. DOGMA-seq adds RNA using a compatible multimodal workflow | Combines regulatory and protein information, with an RNA extension | Modality-specific capture biases and antibody dependence [Mimitou et al. (2021)](https://doi.org/10.1038/s41587-021-00927-2). |

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/scnmt-seq.jpg" alt="scNMT-seq couples RNA sequencing to cytosine measurements of endogenous methylation and experimentally labeled accessibility." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 52.</strong> scNMT-seq couples RNA sequencing to cytosine measurements of endogenous methylation and experimentally labeled accessibility. <a href="https://www.nature.com/articles/s41467-018-03149-4/figures/1">Clark et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/sci-car.jpg" alt="In sci-CAR, combinatorial indexes link the RNA and accessible-DNA libraries from each nucleus." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 53.</strong> In sci-CAR, combinatorial indexes link the RNA and accessible-DNA libraries from each nucleus. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC6571013/#F1">Cao et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/snare.png" alt="SNARE-seq captures nuclear RNA and tagmented DNA together on a bead." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 54.</strong> The SNARE-seq workflow in panel a uses a splint oligonucleotide to capture accessible chromatin fragments alongside nuclear RNA. <a href="https://www.nature.com/articles/s41587-019-0290-0/figures/1">Chen et al. (2019), Fig. 1</a>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/asap-seq.png" alt="ASAP-seq captures antibody-derived barcodes alongside transposed chromatin fragments." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 55.</strong> ASAP-seq captures antibody-derived barcodes alongside transposed chromatin fragments. <a href="https://www.nature.com/articles/s41587-021-00927-2/figures/1">Mimitou et al. (2021), Fig. 1</a>.
    </figcaption>
</figure>

# 4. Single-cell chromosome-conformation sequencing

A chromosome-conformation assay asks which genomic regions were close enough to yield a proximity-ligation product in a nucleus. A chromatin-accessibility assay asks where transposase could reach DNA. These observations can be compared at the same regulatory element, but they measure different properties. A ligation junction supports proximity at fixation. It does not specify a physical distance or establish regulatory activity. [Nagano et al. (2013)](https://doi.org/10.1038/nature12593), [Dautle and Chen (2025)](https://doi.org/10.1002/advs.202412232).

## 4.1 Single-cell Hi-C

**Contact capture.** In single-cell Hi-C, crosslinking preserves chromatin associations. Restriction digestion, end labeling and proximity ligation create junctions between DNA fragments. Recovering libraries from individual nuclei preserves the cellular origin of each junction. Mapping the two ends of a read pair locates the interacting fragments. Contacts within one chromosome are termed *cis* contacts, and those between chromosomes are termed *trans* contacts. [Nagano et al. (2013)](https://doi.org/10.1038/nature12593).

**Resolution and sparsity.** A contact matrix groups the two mapped positions into genomic bins. Smaller bins increase the number of possible bin pairs, leaving more entries empty at a given depth. A zero in one nucleus can reflect undersampling. Pooling contacts from cells of the same type can reveal a reproducible domain or loop, but the resulting map describes a population. Comparisons should report unique contacts per nucleus, the distribution of genomic distances and the number of nuclei contributing to each aggregate. [Dautle and Chen (2025)](https://doi.org/10.1002/advs.202412232).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/single-cell-hi-c.jpg" alt="Single-cell Hi-C preserves ligation junctions from individual nuclei so that contact maps can be compared across cells." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 56.</strong> Single-cell Hi-C preserves ligation junctions from individual nuclei so that contact maps can be compared across cells. <a href="https://www.nature.com/articles/nature12593/figures/1">Nagano et al. (2013), Fig. 1</a>.
    </figcaption>
</figure>

## 4.2 Single-nucleus methyl-3C sequencing

**sn-m3C-seq** combines in situ chromosome conformation capture (3C) with bisulfite sequencing of individual nuclei. The mapping positions of a ligation product provide contact information, while the cytosine calls report modification at covered bases. Lee and colleagues used methylation profiles to distinguish cell types in human cortex and then compared their chromatin contacts. A nucleus with enough methylation data for classification may still have few informative long-range contacts. [Lee et al. (2019)](https://doi.org/10.1038/s41592-019-0547-z).

**Commercial reagents.** The Arima 3C for Single Cell Kit supplies the proximity-ligation chemistry. To obtain single-nucleus methylomes and contacts, the downstream workflow must preserve nuclear identity through sorting, conversion and indexed library preparation. The kit alone produces proximity-ligated material. [Active Motif, Arima 3C for Single Cell Kit](https://www.activemotif.com/catalog/1412/arima-3c-single-cell-kit), [Lee et al. (2019)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6765423/).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/sn-m3c-seq.png" alt="In situ proximity ligation precedes single-nucleus methylome library preparation." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 57.</strong> The sn-m3C-seq workflow preserves spatial information in ligation junctions and cytosine modification information in the sequence of the same DNA fragments. <a href="https://www.nature.com/articles/s41592-019-0547-z/figures/1">Lee et al. (2019), Fig. 1</a>.
    </figcaption>
</figure>

## 4.3 Droplet Hi-C and Paired Hi-C

**Droplet Hi-C** indexes nuclei carrying proximity-ligated DNA using a commercial droplet microfluidic system. Ligation precedes transposition and droplet barcoding, so mapped fragments can report chromosome contacts. Although the method uses Chromium components, it requires a dedicated research workflow to generate and identify ligation junctions. Its throughput supports comparison of contact patterns across many cell populations. [Chang et al. (2025)](https://doi.org/10.1038/s41587-024-02447-1).

**Paired Hi-C** adds nuclear RNA profiling. Transcripts can identify a neuronal subtype, allowing contacts to be aggregated within that subtype. A claim that a specific transcript and contact co-occur in an individual nucleus requires evidence for both in that nucleus. The assay therefore has different coverage requirements for cell-type annotation and for direct tests of co-occurrence. [Chang et al. (2025)](https://pubmed.ncbi.nlm.nih.gov/39424717/).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/droplet-hic.png" alt="Droplet-based barcoding of nuclei containing proximity-ligated DNA." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 58.</strong> Panel a shows where droplet indexing enters the Hi-C workflow. The remaining panels illustrate assay performance and the separation of cell populations in mouse cortex. <a href="https://www.nature.com/articles/s41587-024-02447-1/figures/1">Chang et al. (2025), Fig. 1</a>.
    </figcaption>
</figure>

## 4.4 CHARM

**CHARM** records chromosome contacts, a selected histone modification, chromatin accessibility and RNA in the same cell. Proximity ligation captures contacts, reverse transcription captures RNA, and two forms of tagmentation distinguish accessible DNA from DNA near an antibody-selected histone mark. Sequence identifiers distinguish these products during analysis. [Chen et al. (2026)](https://doi.org/10.1038/s41586-026-10322-z), [Kim et al. (2026), technical overview](https://doi.org/10.1038/s41392-026-02874-3).

A candidate enhancer illustrates the value of the joint measurement. A study can examine whether the enhancer is accessible, carries the selected histone mark and contacts a promoter in cells expressing the associated gene. Sparse recovery in any of the four assays limits how often all four observations can be made in one cell. The study demonstrated this approach in mouse embryonic stem cells and cortical tissue. [Chen et al. (2026)](https://pubmed.ncbi.nlm.nih.gov/41922764/).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/charm.png" alt="CHARM retains a common cell identity across four measurements, including chromosome contacts and gene expression." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 59.</strong> CHARM retains a common cell identity across four measurements, including chromosome contacts and gene expression. <a href="https://www.nature.com/articles/s41586-026-10322-z/figures/1">Chen et al. (2026), Fig. 1</a>.
    </figcaption>
</figure>

# 5. Single-cell DNA sequencing

Single-cell DNA sequencing measures genomic sequence or copy number directly. Unlike RNA, a diploid autosomal locus usually has only two template copies before replication. Failure to capture one allele can therefore appear as homozygosity, and an early amplification error can resemble a somatic variant. **Allelic dropout, coverage breadth, coverage uniformity, and amplification error** are distinct performance characteristics. [Zong et al. (2012)](https://doi.org/10.1126/science.1229164), [Gonzalez-Pena et al. (2021)](https://doi.org/10.1073/pnas.2024176118).

| Research question | Suitable strategy | Evidence needed |
| --- | --- | --- |
| Which cells share a large chromosomal gain? | Shallow single-cell genome sequencing, including DLP+ | A reproducible shift in read depth across neighboring genomic bins. [Laks et al. (2019)](https://doi.org/10.1016/j.cell.2019.10.026). |
| Which sequence variants occur outside a predefined panel? | Whole-genome amplification followed by deep sequencing | Sufficient breadth, allelic balance and independent support to distinguish variants from amplification errors. [Gonzalez-Pena et al. (2021)](https://doi.org/10.1073/pnas.2024176118). |
| Do two known mutations occur in the same clone? | Targeted single-cell DNA sequencing | Reliable calls at both loci in the same cells, with doublets and allelic dropout assessed. [Pellegrino et al. (2018)](https://doi.org/10.1101/gr.232272.117). |
| Does a clone have a distinct surface phenotype? | Paired DNA and antibody-tag profiling | Genotypes and informative protein measurements from the same cells. [Miles et al. (2020)](https://doi.org/10.1038/s41586-020-2864-x). |

## 5.1 Whole-genome amplification with MDA, MALBAC and PTA

**General workflow.** Isolate one cell or nucleus, lyse it, expose genomic DNA, amplify or directly tag the DNA, construct an indexed library, and sequence. Whole-genome amplification (WGA) increases DNA yield, although some genomic regions and alleles can remain underrepresented. [Navin et al. (2011)](https://doi.org/10.1038/nature09807), [Gonzalez-Pena et al. (2021)](https://doi.org/10.1073/pnas.2024176118).

| Method | Mechanism | Advantages | Limitations and technical parameters |
| --- | --- | --- | --- |
| Multiple displacement amplification (MDA) | Random primers initiate isothermal synthesis by highly processive, strand-displacing Φ29 DNA polymerase. Displaced products support further priming | A proofreading polymerase generates long amplification products | Uneven branching amplification, chimeras, contamination sensitivity, and allelic dropout. A high DNA yield can coexist with incomplete genome coverage [Dean et al. (2002)](https://doi.org/10.1073/pnas.082089499), [Hellani et al. (2004)](https://doi.org/10.1093/molehr/gah114). |
| Multiple annealing and looping-based amplification cycles (MALBAC) | Quasi-linear preamplification uses primers with common and random segments. Completed products form loops, reducing their reuse during preamplification. Subsequent PCR generates sufficient material | More uniform representation than conventional MDA in the original comparison, supporting copy-number and variant measurements | PCR and preamplification errors remain. In one human cell, at least one read covered approximately 93% of the genome at 25× mean depth [Zong et al. (2012)](https://doi.org/10.1126/science.1229164). |
| Primary template-directed amplification (PTA) | Φ29-based synthesis incorporates exonuclease-resistant terminators. Shorter daughter products undergo limited reamplification, favoring synthesis from original genomic templates | Improved coverage uniformity, allelic balance, and variant detection in the original comparisons | Sequencing each genome remains costly, and incomplete recovery can bias genotypes. The study reported greater than 95% genome capture under its tested conditions [Gonzalez-Pena et al. (2021)](https://doi.org/10.1073/pnas.2024176118). |

**Commercial implementation of PTA.** BioSkryb’s ResolveDNA workflow starts with a single cell or nucleus in each well. Following lysis, terminator-modulated amplification favors copying the primary genomic templates. The amplified products undergo separate sequencing-library preparation and indexing. Retaining the well identity allows genotype calls to be traced to a sorted cell. The extent of allelic dropout must still be evaluated at the loci of interest. [ResolveDNA, TAS-087, p. 3](https://static.bioskryb.com/images/Resolve_DNA_SC_Core_384_Uno_TAS_087_a2533599d9.pdf#page=3), [Gonzalez-Pena et al. (2021)](https://doi.org/10.1073/pnas.2024176118).

**Interpreting amplification benchmarks.** Breadth is the fraction of a genome covered at a specified depth. Mean depth averages coverage across positions. At a heterozygous locus, even deep coverage can represent only one allele. In a comparison of six amplification methods across 230 human cells, REPLI-g provided broad genome coverage, whereas Ampli1 showed the lowest allelic dropout. The study did not include PTA. The comparison illustrates why variant calling and copy-number profiling need different performance measures. [Estévez-Gómez et al. (2025)](https://doi.org/10.1016/j.crmeth.2025.101025), [Navin et al. (2011)](https://doi.org/10.1038/nature09807), [Zong et al. (2012)](https://doi.org/10.1126/science.1229164), [Gonzalez-Pena et al. (2021)](https://doi.org/10.1073/pnas.2024176118).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/pta.jpg" alt="The comparison with MDA shows how limiting the reamplification of daughter products directs PTA toward primary genomic templates." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 60.</strong> The comparison with MDA shows how limiting the reamplification of daughter products directs PTA toward primary genomic templates. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC8214697/#fig01">Gonzalez-Pena et al. (2021), Fig. 1</a>.
    </figcaption>
</figure>

## 5.2 Targeted droplet DNA sequencing and Mission Bio Tapestri

**Principle and workflow.** The droplet method developed by Pellegrino et al. separates cell lysis from barcoding/amplification. Cells are first encapsulated and lysed. Processed lysate droplets are then combined with barcoding reagents and target-specific PCR primers. Multiplex PCR amplifies selected genomic loci while attaching cellular indexes. Pooled amplicon sequencing recovers multilocus genotypes from individual cells. [Pellegrino et al. (2018)](https://doi.org/10.1101/gr.232272.117).

**Targeted genotyping.** The original study used a 62-amplicon panel for acute myeloid leukemia. Concentrating reads on selected loci makes it possible to test whether mutations co-occur in thousands of individual cells. To estimate the frequency of a mutation pair, use cells with reliable calls at both loci as the denominator. [Pellegrino et al. (2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC6120635/).

**Limitations.** A doublet can mimic co-occurrence of mutations from distinct clones. Allelic dropout can make a heterozygous cell appear homozygous, and primer-site variation can impair amplification of one allele. Cells without a usable genotype at a locus should remain unclassified at that locus. Variants outside the panel are inaccessible. [Pellegrino et al. (2018)](https://doi.org/10.1101/gr.232272.117).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/targeted-droplet-dna.jpg" alt="Cell lysis and target-specific barcoded amplification take place in successive droplet operations." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 61.</strong> Cell lysis and target-specific barcoded amplification take place in successive droplet operations. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC6120635/#GR232272PELF1">Pellegrino et al. (2018), Fig. 1</a>.
    </figcaption>
</figure>

**Tapestri DNA + Protein.** Oligonucleotide-labeled antibodies provide surface-marker counts alongside targeted DNA genotypes. In myeloid malignancies, Miles and colleagues used this pairing to relate clonal genotypes to immunophenotypes. The assay can test whether cells carrying the same combination of mutations occupy several phenotypic states. Its resolution depends on both the amplicon panel and the selected antibodies. [Miles et al. (2020)](https://doi.org/10.1038/s41586-020-2864-x), [Mission Bio, DNA + Protein workflow](https://support.missionbio.com/hc/en-us/article_attachments/18345161765655#page=9).

**Tapestri Triomics.** In September 2026 Mission Bio announced simultaneous measurement of DNA, RNA and protein in the same cell. The workflow links targeted amplification products and antibody-derived tags through cell barcodes. This extends a genotype–phenotype comparison to the expression of selected transcripts. The manufacturer’s data describe the product configuration. The earlier DNA + Protein study evaluated only two modalities. [Mission Bio, Triomics announcement](https://www.missionbio.com/press/triomics-announcement), [assay design and data](https://www.missionbio.com/capabilities/triomics).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/tapestri-triomics.png" alt="The Tapestri Triomics workflow connects DNA and RNA targets to antibody-derived tags." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 62.</strong> Tapestri Triomics. The manufacturer’s schematic shows how cell indexing links nucleic acid amplicons and protein tags during targeted amplification. <a href="https://www.missionbio.com/capabilities/triomics">Mission Bio, Tapestri Single-Cell Triomics workflow</a>.
    </figcaption>
</figure>

## 5.3 Single-nucleus genome sequencing, LIANTI and DLP+

| Method | Principle | Advantages | Limitations |
| --- | --- | --- | --- |
| Single-nucleus sequencing with degenerate-primer amplification | Flow-sort nuclei, amplify genomic material, and sequence shallowly for copy-number profiles | Resolves cellular copy-number heterogeneity | Sparse sequence representation limits comprehensive single-nucleotide variant detection [Navin et al. (2011)](https://doi.org/10.1038/nature09807). |
| LIANTI | Tn5 inserts T7-promoter-containing sequences. IVT and subsequent conversion amplify genomic fragments | Linear amplification reduces some amplification biases and permits fine-scale copy-number analysis | Multistep chemistry, incomplete locus recovery and sequencing errors remain [Chen et al. (2017)](https://doi.org/10.1126/science.aak9787). |
| DLP+ | Image-guided single-cell dispensing and direct Tn5 library construction without a separate pre-library WGA step | Image-linked genome profiles from scalable, shallow whole-genome libraries | Shallow libraries favor copy-number and replication measurements. Pooling data within a clone increases aggregate depth while leaving per-cell genotypes sparse [Laks et al. (2019)](https://doi.org/10.1016/j.cell.2019.10.026). |

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/lianti.jpg" alt="LIANTI introduces a T7 promoter by transposition and uses transcription to amplify genomic fragments linearly." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 63.</strong> LIANTI introduces a T7 promoter by transposition and uses transcription to amplify genomic fragments linearly. <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC5538131/#F1">Chen et al. (2017), Fig. 1</a>.
    </figcaption>
</figure>

## 5.4 G&T-seq

G&T-seq captures polyadenylated RNA on oligo(dT) beads and physically separates it from the genomic DNA of the same cell. The two fractions undergo RNA sequencing and whole-genome amplification independently, linking genotype to transcriptional state. Separation can lose material, and each fraction retains the sampling and amplification biases of its own library chemistry. [Macaulay et al. (2015)](https://doi.org/10.1038/nmeth.3370).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/single-cell-sequencing/gt-seq.jpg" alt="G&amp;T-seq physically separates polyadenylated RNA from genomic DNA before the two libraries are prepared." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 64.</strong> G&amp;T-seq physically separates polyadenylated RNA from genomic DNA before the two libraries are prepared. <a href="https://www.nature.com/articles/nmeth.3370/figures/1">Macaulay et al. (2015), Fig. 1</a>.
    </figcaption>
</figure>

# References

> 1. Kolodziejczyk AA, Kim JK, Svensson V, et al. [The Technology and Biology of Single-Cell RNA Sequencing](https://doi.org/10.1016/j.molcel.2015.04.005). *Molecular Cell* **58**, 610–620 (2015).
> 2. Schwartzman O, Tanay A. [Single-cell epigenomics: techniques and emerging applications](https://doi.org/10.1038/nrg3980). *Nature Reviews Genetics* **16**, 716–726 (2015).
> 3. Gawad C, Koh W, Quake SR. [Single-cell genome sequencing: current state of the science](https://doi.org/10.1038/nrg.2015.16). *Nature Reviews Genetics* **17**, 175–188 (2016).
> 4. Macaulay IC, Ponting CP, Voet T. [Single-Cell Multiomics: Multiple Measurements from Single Cells](https://doi.org/10.1016/j.tig.2016.12.003). *Trends in Genetics* **33**, 155–168 (2017).
> 5. Ziegenhain C, Vieth B, Parekh S, et al. [Comparative Analysis of Single-Cell RNA Sequencing Methods](https://doi.org/10.1016/j.molcel.2017.01.023). *Molecular Cell* **65**, 631–643.e4 (2017).
> 6. Svensson V, Vento-Tormo R, Teichmann SA. [Exponential scaling of single-cell RNA-seq in the past decade](https://doi.org/10.1038/nprot.2017.149). *Nature Protocols* **13**, 599–604 (2018).
> 7. Stuart T, Satija R. [Integrative single-cell analysis](https://doi.org/10.1038/s41576-019-0093-7). *Nature Reviews Genetics* **20**, 257–272 (2019).
> 8. Luecken MD, Theis FJ. [Current best practices in single‐cell RNA‐seq analysis: a tutorial](https://doi.org/10.15252/msb.20188746). *Molecular Systems Biology* **15**, e8746 (2019).
> 9. Ding J, Adiconis X, Simmons SK, et al. [Systematic comparison of single-cell and single-nucleus RNA-sequencing methods](https://doi.org/10.1038/s41587-020-0465-8). *Nature Biotechnology* **38**, 737–746 (2020).
> 10. Mereu E, Lafzi A, Moutinho C, et al. [Benchmarking single-cell RNA-sequencing protocols for cell atlas projects](https://doi.org/10.1038/s41587-020-0469-4). *Nature Biotechnology* **38**, 747–755 (2020).
> 11. Denisenko E, Guo BB, Jones M, et al. [Systematic assessment of tissue dissociation and storage biases in single-cell and single-nucleus RNA-seq workflows](https://doi.org/10.1186/s13059-020-02048-6). *Genome Biology* **21**, 130 (2020).
> 12. Chen W, Zhao Y, Chen X, et al. [A multicenter study benchmarking single-cell RNA sequencing technologies using reference samples](https://doi.org/10.1038/s41587-020-00748-9). *Nature Biotechnology* **39**, 1103–1114 (2021).
> 13. Carter B, Zhao K. [The epigenetic basis of cellular heterogeneity](https://doi.org/10.1038/s41576-020-00300-0). *Nature Reviews Genetics* **22**, 235–250 (2021).
> 14. Minnoye L, Marinov GK, Krausgruber T, et al. [Chromatin accessibility profiling methods](https://doi.org/10.1038/s43586-020-00008-9). *Nature Reviews Methods Primers* **1**, 10 (2021).
> 15. Squair JW, Gautier M, Kathe C, et al. [Confronting false discoveries in single-cell differential expression](https://doi.org/10.1038/s41467-021-25960-2). *Nature Communications* **12**, 5692 (2021).
> 16. Vandereyken K, Sifrim A, Thienpont B, Voet T. [Methods and applications for single-cell and spatial multi-omics](https://doi.org/10.1038/s41576-023-00580-2). *Nature Reviews Genetics* **24**, 494–515 (2023).
> 17. De Rop FV, Hulselmans G, Flerin C, et al. [Systematic benchmarking of single-cell ATAC-sequencing protocols](https://doi.org/10.1038/s41587-023-01881-x). *Nature Biotechnology* **42**, 916–926 (2024).
> 18. Cole AG. [Establishing single cell RNA transcriptomics: a brief guide](https://doi.org/10.1186/s12983-025-00579-x). *Frontiers in Zoology* **22**, 25 (2025).
> 19. De Simone M, Hoover J, Lau J, et al. [A comprehensive analysis framework for evaluating commercial single-cell RNA sequencing technologies](https://doi.org/10.1093/nar/gkae1186). *Nucleic Acids Research* **53**, gkae1186 (2025).
> 20. Dautle MA, Chen Y. [Single-Cell Hi-C Technologies and Computational Data Analysis](https://doi.org/10.1002/advs.202412232). *Advanced Science* **12**, e2412232 (2025).
> 21. Estévez-Gómez N, Prieto T, Tomás L, et al. [Differential performance of strategies for single-cell whole-genome amplification](https://doi.org/10.1016/j.crmeth.2025.101025). *Cell Reports Methods* **5**, 101025 (2025).
> 22. Elz AE, Gratz D, Long A, et al. [Evaluating the practical aspects and performance of commercial single-cell RNA sequencing technologies](https://doi.org/10.1093/nargab/lqaf215). *NAR Genomics and Bioinformatics* **8**, lqaf215 (2026).
