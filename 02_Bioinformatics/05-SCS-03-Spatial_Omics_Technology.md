---
Title: Spatial Omics Technologies
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2024-05-27
Modified: 2026-12-12
ai-usage: Original draft by author; text revised and expanded with the assistance of AI.
---
# 1. Introduction

A spatial assay must recover two pieces of information together: **what was detected** and **where it was detected**. In laser microdissection, the coordinate belongs to a piece of tissue. In array sequencing, it belongs to a capture probe whose address is recovered from a sequencing read. In multiplex RNA imaging, the microscope localizes a fluorescent signal and a sequence of optical readouts identifies its target. These three designs produce a region profile, a matrix of counts per capture address, and a table of molecule coordinates, respectively. The unit of observation determines which spatial questions the data can resolve. [Spatial multiplexing and omics](https://doi.org/10.1038/s43586-024-00330-6).

![Spatial transcriptomics timeline with diagrams of hybridization, in situ sequencing and spatial barcoding](../99_Assets/images/spatial-transcriptomics-PMC10781722-gr1.jpg)

*Figure 1. Spatial transcriptomics through 2022. Follow the arrows within each panel to compare optical decoding in MERFISH, local amplification in FISSEQ and orthogonal barcode delivery in DBiT-seq. The historical dates in the original illustration include earlier milestones such as laser microdissection. Section 1.2 dates the specific published implementations, including laser capture microdissection in 1996.* [A guidebook of spatial transcriptomic technologies, data resources and analysis approaches, Fig. 1](https://doi.org/10.1016/j.csbj.2023.01.016).

## 1.1 Spatial indexing and the unit of observation

In [single-cell sequencing](05-SCS-01-Single-cell_Omics_Technology.md), a cell barcode identifies molecules recovered together. A spatial barcode identifies a physical address. Assigning those molecules to a cell requires knowing how that address overlaps the tissue. A unique molecular identifier (UMI) serves a separate purpose: it helps count captured molecules after amplification.

![Regional collection, array capture and in situ imaging assign position at different stages of an RNA assay](../99_Assets/images/spatial-omics-coordinate-principles.png)

*Figure 2. Three ways to retain spatial information. From left to right, the spatial unit is a collected outline, a barcoded capture feature, or an optically localized signal. In the last design, grouping molecules into cells requires a separate assignment step. Schematic, not to scale.*

| Property | What to compare between technologies |
| --- | --- |
| Spatial resolution | Feature **width** describes the sampled area. **Pitch** measures center-to-center spacing. **Effective resolution** depends on diffusion, optics, registration and the number of detections available to resolve a structure. |
| Molecular coverage | Poly(A) capture samples expressed polyadenylated transcripts. Probe panels interrogate designed sequences. Antibodies interrogate epitopes. Mass spectrometry detects molecules that the preparation and ion source can recover. |
| Sensitivity | Compare molecules detected per unit area or per cell for shared targets and comparable specimens. A larger panel increases the number of possible targets. Detection of a weak target still depends on its abundance and assay efficiency. |
| Cell assignment | A cell-sized spot can mix several cells. A subcellular spot can contain only a small fraction of one cell’s RNA. Imaging resolves molecular positions, while the accuracy of a cell profile depends on its boundary mask. |
| Area and specimen | Distinguish total slide area, usable capture area and area actually imaged. Check fresh-frozen, fixed-frozen and formalin-fixed paraffin-embedded (FFPE) compatibility for the specific chemistry. |

**Reading a benchmark.** When comparing capture arrays, hold sequencing depth and tissue area constant and examine signal spread across a sharp boundary alongside the number of molecules recovered. Diffusion can increase the number of occupied features while blurring that boundary. For imaging panels, restrict detection comparisons to shared genes and inspect unassigned transcripts separately. Segmentation changes the count per cell even when the number of detections in the field stays fixed. [You et al. (2024)](https://doi.org/10.1038/s41592-024-02325-3), [Cervilla et al. (2026)](https://doi.org/10.1186/s13059-026-03937-y).

## 1.2 Development timeline

The timeline uses the year of first journal publication, including online publication ahead of print. Product entries give the year of the cited technical document. Sources were checked on 12 December 2026.

| Year | Technology | Technical contribution |
| --- | --- | --- |
| 1996 | Laser capture microdissection | Microscopic selection linked extracted material to an outlined tissue region. |
| 1997 | MALDI imaging mass spectrometry | Raster sampling reconstructed two-dimensional ion maps from mass spectra. |
| 2006 | DESI tissue imaging | Charged droplets sampled tissue surfaces at atmospheric pressure. |
| 2008 | Multiple-probe smFISH | Many singly labeled probes made individual mRNAs visible as fluorescent spots. |
| 2013 | Targeted ISS | Local amplification enabled short target-identifying sequences to be read in fixed tissue. |
| 2014 | FISSEQ | Sequencing locally amplified cDNA preserved the positions of RNA-derived reads. |
| 2014 | Imaging mass cytometry | Metal-tagged antibodies linked multiplex protein measurements to laser ablation coordinates. |
| 2015 | MERFISH | Error-robust optical codes identified individual RNAs across imaging rounds. |
| 2016 | Spatial Transcriptomics | Printed capture spots linked pooled RNA sequencing to tissue coordinates. |
| 2018 | CODEX | DNA-indexed antibodies enabled cyclic fluorescence readout of many epitopes in one section. |
| 2018 | STARmap | Hydrogel embedding retained amplified RNA targets for three-dimensional in situ sequencing. |
| 2019 | Slide-seq | Decoded bead positions linked captured transcripts to roughly 10 µm beads. |
| 2019 | seqFISH+ | Sequential pseudocolors distributed RNA signals over imaging rounds to reduce optical crowding. |
| 2020 | DBiT-seq | Perpendicular barcode flows gave RNA and antibody-derived tags a shared tissue address. |
| 2020 | GeoMx DSP | Patterned illumination released molecular tags from selected compartments for counting. |
| 2020 | Slide-seqV2 | Improved bead synthesis, indexing and library preparation increased RNA recovery. |
| 2021 | Seq-Scope | Sequenced clusters on a flow cell supplied a dense map of capture addresses. |
| 2021 | Slide-DNA-seq | Bead-indexed genomic fragments supported spatial copy-number profiling. |
| 2022 | Stereo-seq | Patterned DNA nanoballs enabled dense RNA capture across large fields. |
| 2022 | CosMx SMI | Cyclic fluorescent barcode imaging localized RNA and protein targets in fixed tissue. |
| 2022 | Deep visual proteomics | Image-based selection guided laser dissection for peptide identification by mass spectrometry. |
| 2023 | Spatial ATAC–RNA-seq | Spatial indexing paired chromatin accessibility with RNA expression on one section. |
| 2023 | Spatial CUT&Tag–RNA-seq | Antibody-directed tagmentation linked a selected histone mark to RNA at shared positions. |
| 2023 | Slide-tags | Position-indexed oligonucleotides labeled nuclei before isolation for single-nucleus sequencing. |
| 2024 | Visium HD (technical note) | Contiguous 2 × 2 µm barcoded squares supported flexible spatial binning. |
| 2024 | Xenium Prime 5K (technical note) | Local amplification and optical decoding enabled imaging of a roughly 5,000-gene panel. |
| 2025 | CosMx Human Whole Transcriptome (product bulletin) | A transcriptome-scale probe panel expanded the range of targets accessible to optical decoding. |
| 2026 | DBiTplus | Preserving the section during cDNA retrieval enabled subsequent multiplex protein imaging. |
| 2026 | Seq-Scope-X | Expansion before capture reduced the area of the original specimen sampled by each array feature. |
| 2026 | Spl-ISO-Seq2 | Spatially indexed long reads retained exon connectivity for isoform mapping. |
| 2026 | Spatial-ATAC-Hi-C | Tissue barcodes linked chromatin contacts and accessibility to the sampled position. |
| 2026 | scSTAMP-seq | Patterned light encoded cell positions on tags recoverable after dissociation. |
| 2026 | Multiplexed DVP (mxDVP) | Multiplex imaging guided microdissection for deep proteomic profiling of selected material. |
| 2026 | Fine-pixel LA-REIMS | Infrared laser ablation supplied a mass spectrometer with material from micrometer-scale sampling positions. |

# 2. Spatial transcriptomics

Two decisions shape an RNA experiment. First, does the assay localize a region, a capture feature or an individual molecule? Second, does it recover a gene count, a designed probe product or sequence spanning multiple exons? Choose the required molecular observation before comparing the dimensions printed on a slide.

| Study objective | Suitable assay design | Decisive constraint |
| --- | --- | --- |
| Profile a predefined tissue compartment | LCM or GeoMx DSP | The collection outline defines the smallest region that can be compared. |
| Survey expressed genes over a section | Visium HD 3′, Slide-seqV2 or Stereo-seq | Tissue compatibility and molecules recovered per unit area determine useful bin size. |
| Locate individual transcripts within cells | smFISH, MERFISH, seqFISH+, Xenium or CosMx | Target coverage, optical crowding and cell-boundary quality govern interpretation. |
| Resolve spatial isoform usage | Spatially indexed long-read cDNA sequencing | The read must span the distinguishing sequence and retain a reliable spatial address. |

## 2.1 Laser capture microdissection and GeoMx DSP

**Principle and workflow.** Image the section, select an anatomical outline or a marker-defined compartment, and collect material from that selection. LCM physically retrieves tissue for extraction. GeoMx uses patterned illumination to release oligonucleotide reporters from bound probes or antibodies and counts the collected tags. The saved outline defines the position of every count in that collection. [Emmert-Buck et al. (1996)](https://doi.org/10.1126/science.274.5289.998), [LCM primer](https://doi.org/10.1038/s43586-025-00453-4), [GeoMx DSP](https://doi.org/10.1038/s41587-020-0472-9).

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **LCM** — collect selected tissue and prepare a separate library or extract | Flexible boundaries and downstream chemistry | Collection is labor-intensive. Small areas yield little input, and pooling removes internal coordinates. | Deep molecular profiling of anatomically identifiable regions |
| **GeoMx DSP** — collect photocleaved tags from illuminated areas or morphology-defined masks | Multiple compartments can be selected in fixed sections | Each collection yields an aggregate. Resolution depends on mask specificity and sufficient reporter counts. | Comparisons of predefined compartments across many specimens |

## 2.2 Spatial Transcriptomics, Visium and Visium HD

**Principle and workflow.** In the original Spatial Transcriptomics design, each capture spot contains probes carrying a known address. [Ståhl et al. (2016)](https://doi.org/10.1126/science.aaf2403).

1. Image the section and register it to the capture grid.
2. Release polyadenylated RNA onto the underlying oligo(dT) probes. Reverse transcription links transcript-derived sequence to the spatial barcode.
3. Pool the library and sequence it. Map the transcript sequence to a gene and the barcode to a position.
4. Count molecules at each address and overlay the matrix on the registered tissue image.

**Chemistry and readout.** Visium HD describes the dense array geometry. The probe-based assay captures products of adjacent probes that hybridize to designed RNA targets. The HD 3′ assay captures polyadenylated RNA from fresh-frozen tissue. Choosing the chemistry therefore determines both specimen compatibility and which transcripts can enter the library.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Conventional Visium** — capture on spaced spots about 55 µm in diameter | Broad spatial survey with aligned histology | Gaps between spots and multicellular sampling limit fine localization. | Tissue-scale expression gradients and anatomical domains. [Technology comparison](https://pmc.ncbi.nlm.nih.gov/articles/PMC10453065/) |
| **Visium HD** — capture on contiguous 2 × 2 µm barcoded squares | Fine sampling with flexible binning. An 8 × 8 µm bin combines 16 squares. | Fine bins can be sparse. Aggregation across cell borders mixes RNA. Probe-based HD covers its designed targets. | Dense section-wide mapping, including FFPE with compatible probe chemistry. **HD 3′** uses poly(A) capture on fresh-frozen sections when a predefined gene panel is undesirable. [HD technical note](https://cdn.10xgenomics.com/image/upload/v1728078402/support/documents/CG000686_VisiumHDSpatialGeneExpressionPerformance_TechnicalNote_RevA.pdf), [HD 3′ assay](https://www.10xgenomics.com/support/spatial-gene-expression-hd-three-prime) |

## 2.3 Slide-seq, Slide-seqV2 and Stereo-seq

**Principle and workflow.** Both designs require a map from barcode to physical position. Slide-seq decodes a layer of barcoded beads before interpreting the captured RNA. Stereo-seq uses a patterned array of DNA nanoballs. After tissue RNA is captured and sequenced, the coordinate identifier restores its address and the molecular identifier supports duplicate removal. Figures 3 and 4 trace a captured transcript from the array to its sequencing reads.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Slide-seq / Slide-seqV2** — decode the positions of roughly 10 µm barcoded beads and capture RNA onto them | Near-cellular sampling with broad gene coverage. V2 improves molecular recovery. | Bead positions require decoding, and the amount of RNA recovered per bead varies. | Thin structures requiring finer sampling than conventional spots. [Slide-seq](https://doi.org/10.1126/science.aaw1219), [Slide-seqV2](https://doi.org/10.1038/s41587-020-0739-1) |
| **Stereo-seq** — patterned DNA nanoballs carry coordinate identifiers that tag captured molecules | Submicrometer sampling pitch over large fields | Native features are sparse. Binning, RNA spread and cell segmentation govern effective resolution. | Broad RNA surveys that require both large fields and flexible spatial aggregation. [Stereo-seq](https://doi.org/10.1016/j.cell.2022.04.003) |

![Stereo-seq workflow linking a patterned capture array to spatial gene expression](../99_Assets/images/Stereo-seq_workflow.jpg)

*Figure 3. Stereo-seq capture and readout. The array’s coordinate identifier links the sequencing library to the position of a DNA nanoball. Neighboring addresses can be combined after sequencing.* [Stereo-seq method](https://doi.org/10.1016/j.cell.2022.04.003).

![Stereo-seq library diagram showing spatial and molecular identifiers and the cDNA insert](../99_Assets/images/Stereo-seq_reads_structure.png)

*Figure 4. How to read a spatial library. The coordinate identifier retrieves the array position, the molecular identifier helps collapse amplification duplicates, and the cDNA insert identifies the transcript. These fields answer different questions even though they travel through sequencing together.* [Stereo-seq method](https://doi.org/10.1016/j.cell.2022.04.003).

## 2.4 Seq-Scope, Seq-Scope-X and Spl-ISO-Seq2

**Seq-Scope workflow.** The first sequencing run identifies the barcode at each cluster on a flow cell. Exposing the RNA capture sequence converts the mapped clusters into an array. Tissue RNA binds to the array, and a second run reads the resulting library. Matching barcodes between runs brings the transcript sequences back to their capture positions. Dense clusters suit fine-scale expression mapping, although each cluster samples little material and reliable localization depends on recovering the barcode in both runs. [Cho et al. (2021)](https://doi.org/10.1016/j.cell.2021.05.010).

**Extensions of array capture.** Seq-Scope-X changes the physical scale before capture: expansion separates nearby molecules, so the same size feature covers a smaller area in the original specimen. Spl-ISO-Seq2 changes the sequence information recovered after capture: a long read can link distant splice junctions to one spatial address. The first method is selected for localization, the second for transcript structure.

| Method | Principle and added capability | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Seq-Scope-X** | Expand the specimen before transferring molecules to a dense barcoded array. One array feature then samples a smaller distance in the original tissue. | Expansion uniformity, molecular retention and transfer efficiency govern the usable resolution. | Mapping fine RNA distributions with broad sequence-based coverage. [Seq-Scope-X (2026)](https://doi.org/10.1038/s41467-026-69346-8) |
| **Spl-ISO-Seq2** | Long reads retain exon connectivity and the spatial barcode of a captured cDNA. A dense array extends spatial isoform sequencing to a reported 500 nm sampling scale. | Isoforms need sufficiently informative reads. Low read counts per fine feature limit isoform-level estimates. | Spatial alternative splicing and transcript isoform usage. [Spl-ISO-Seq2 (2026)](https://doi.org/10.1038/s41592-026-03211-w) |

## 2.5 smFISH, MERFISH and seqFISH+

**Principle and workflow.** In single-molecule fluorescence in situ hybridization (smFISH), a set of fluorescent probes makes one RNA visible as a spot. Multiplex imaging adds an identity code that can be read at that spot over successive rounds.

1. Hybridize target-specific probes to RNAs retained in the specimen.
2. Image the available fluorescence channels. In sequential assays, change the readout probes and image the same field again.
3. Align the rounds, identify signals at corresponding coordinates, and decode the signal pattern into a target name.
4. Retain the molecule coordinates for localization or assign detections to image-derived cell masks for cell-level counts.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **smFISH** — multiple probes directly label each target RNA | Individual transcripts can be counted and localized with few imaging rounds | Simultaneously distinguishable targets are limited by optical channels and crowding | Localization or independent validation of a small set of RNAs. [Raj et al. (2008)](https://doi.org/10.1038/nmeth.1253) |
| **MERFISH / MERSCOPE** — combinatorial binary barcodes with separation between valid codes | Multiplexed single-molecule detection with tolerance for some readout errors | Panel design, signal density and registration affect decoding | High-plex molecule maps where subcellular position matters. [MERFISH](https://doi.org/10.1126/science.aaa6090) |
| **seqFISH+** — sequential hybridization creates pseudocolors and distributes signals over rounds | Large panels with reduced optical crowding per image | Repeated imaging increases acquisition time and registration demands | Broad optical profiling with access to specialized imaging. [seqFISH+](https://doi.org/10.1038/s41586-019-1049-y) |

## 2.6 Targeted in situ sequencing, FISSEQ and STARmap

**Principle and workflow.** Targeted ISS uses a padlock probe whose ends recognize adjacent sequences on target-derived cDNA. Ligation closes the circle and rolling-circle amplification generates a bright localized product. Successive sequencing cycles read the identifying sequence at that spot. FISSEQ forms amplified products from reverse-transcribed RNA, allowing sequence alignment to identify captured transcripts. Target recognition and local amplification determine which molecules ultimately become readable.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Targeted ISS** — target recognition and ligation produce a circle, rolling-circle amplification produces a local signal, and imaging decodes the sequence | Local amplification facilitates detection in fixed material | Probe ligation, amplification efficiency and overlapping products affect recovery | Sequence-specific mapping using a predefined target set. [Targeted ISS](https://doi.org/10.1038/nmeth.2563) |
| **FISSEQ** — reverse-transcribe RNA, amplify the resulting cDNA in place, and read short sequences optically | Can discover sequences without designing a probe for each gene | Sparse recovery and optical overlap limit sensitivity | Exploratory in situ sequencing when panel independence is essential. [FISSEQ](https://doi.org/10.1126/science.1250212) |
| **STARmap** — immobilize amplified targets in a hydrogel and decode them through successive optical sections | Retains three-dimensional relationships within a tissue volume | Probe penetration, imaging depth and acquisition time constrain the accessible volume | Targeted three-dimensional RNA mapping in intact tissue. [Wang et al. (2018)](https://doi.org/10.1126/science.aat5691) |

## 2.7 Xenium and CosMx SMI

**Readout and assay choice.** Both platforms deliver a table of decoded targets and their coordinates. Morphology channels support segmentation, which produces a second result: counts per estimated cell. Molecule-level coordinates are appropriate for subcellular localization. For comparisons between cells, detection sensitivity and assignment near cell boundaries both matter.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Xenium Prime 5K** — target-dependent ligation creates circles for local rolling-circle amplification. Fluorescent probes decode the products over repeated cycles. | Local amplification permits optical detection of a large panel in fresh-frozen or FFPE sections | Probe coverage and successful ligation determine which targets can generate a signal | Molecule localization when the panel covers the required genes. [10x Genomics workflow, p. 4](https://cdn.10xgenomics.com/image/upload/v1721239182/support-documents/CG000775_Prime5K_DataHighlightsTN_RevA_updated.pdf#page=4) |
| **CosMx SMI** — repeated hybridization of fluorescent reporters reads molecular barcodes on target-specific probes | High-plex optical detection with morphology channels for cell assignment | The probe repertoire defines the detectable sequences even for a transcriptome-scale panel | Broad in situ profiling of predefined targets, including RNA and protein imaging with compatible panels. [He et al. (2022)](https://doi.org/10.1038/s41587-022-01483-z), [2025 human whole-transcriptome bulletin](https://brukerspatialbiology.com/wp-content/uploads/2025/04/CosMx_Human_Whole_Transcriptome_Product_Bulletin.pdf) |

## 2.8 Slide-tags and scSTAMP-seq

**Slide-tags.** Barcoded beads at known positions release oligonucleotides that label nearby nuclei in the section. After isolation, each nucleus carries a distribution of spatial tags. The positions of the corresponding beads provide an estimate of its original location. This design suits joint profiling of nuclear RNA and accessible chromatin. Tag spread and recovery limit positional accuracy, and isolated nuclei retain only part of the cellular RNA. [Russell et al. (2023)](https://doi.org/10.1038/s41586-023-06837-4).

**scSTAMP-seq.** Label cells with photocleavable oligonucleotides, apply patterned light while their positions are known, then dissociate and recover the tags alongside single-cell molecular libraries. The tag carries positional information through a workflow that would otherwise discard the tissue arrangement. [scSTAMP-seq (2026)](https://doi.org/10.1038/s41587-026-03328-5).

**Advantages and suitable uses.** Cell-level indexing suits single-cell RNA or epigenome profiling when the original position of each recovered cell is required.

**Limitations.** Optical encoding and tag recovery determine localization accuracy. Dissociation removes the positions of individual RNAs inside the cell.

# 3. Spatial proteomics

Protein identity can come from an antibody with a known target or from peptide fragmentation spectra. Antibody imaging preserves the location of the signal within the tissue. With image-guided proteomics, the dissected outline sets the spatial unit and liquid chromatography coupled to tandem mass spectrometry (LC–MS/MS) identifies proteins in the collected material. [Spatial proteomics overview](https://doi.org/10.1038/s41592-026-03046-5).

## 3.1 CODEX and imaging mass cytometry

**Principle and workflow.** CODEX stains the tissue with indexed antibodies and reads subsets of targets over successive fluorescence cycles. Registering the cycles yields one image channel per antigen. IMC stains with metal-tagged antibodies, ablates successive positions and measures isotope intensities in the released material. Cell-level phenotypes in both assays depend on segmentation of the resulting marker images.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **CODEX** — DNA-tagged antibodies bind epitopes and successive fluorescent readouts reveal the target channels | Many protein markers can be mapped while preserving cell shape and subcellular patterns | Antibody validation, epitope preservation and image registration determine reliability | Multiplex cell phenotyping and protein localization with a defined panel. [CODEX](https://doi.org/10.1016/j.cell.2018.07.010) |
| **Imaging mass cytometry (IMC)** — a laser ablates successive positions and a mass cytometer reads metal-isotope antibody tags | Highly multiplexed protein imaging with little interference from tissue autofluorescence | Ablation consumes the sampled tissue. Acquisition area and panel quality constrain throughput. | Fixed sections requiring many protein channels or showing strong autofluorescence. [IMC](https://doi.org/10.1038/nmeth.2869) |

## 3.2 Deep visual proteomics and mxDVP

**Principle and workflow.** Use the image to define which material to recover, transfer those outlines to laser microdissection, digest the recovered proteins, and identify peptides by LC–MS/MS. In multiplexed DVP, combinations of imaging markers can define the collection. The selection markers determine which cells enter the sample, while peptide spectra determine which proteins can be identified.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Deep visual proteomics (DVP)** — image-guided laser dissection followed by LC–MS/MS | Identifies proteins beyond the markers used to guide collection | Material requirements can require pooling. Each proteome belongs to the collected material. | Protein discovery in optically defined cells or regions. [Mund et al. (2022)](https://doi.org/10.1038/s41587-022-01302-5), [OpenDVP](https://doi.org/10.1038/s41592-026-03262-z) |
| **Multiplexed DVP (mxDVP)** — transfer image-defined contours to laser dissection | Combinations of protein markers guide selection for deeper proteome discovery | Contour transfer and material recovery constrain purity and depth. Protein localization within the collected area is lost on extraction. | Proteome discovery when selection requires a combination of imaging markers. [Multiplexed DVP (mxDVP) (2026)](https://doi.org/10.1038/s41467-026-77890-6) |

# 4. Spatial metabolomics and lipidomics

## 4.1 MALDI and DESI mass spectrometry imaging

**Principle and workflow.** Acquire a mass spectrum at each sampling position. Select a mass-to-charge interval and display its intensity across positions to reconstruct an ion image. Ion intensity depends on both abundance and local ionization efficiency. Adducts and isomers complicate identification, so retain the measured mass and the evidence from fragmentation or standards when assigning a compound. [Molecular identification in MSI](https://pubmed.ncbi.nlm.nih.gov/35822576/).

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **MALDI-MSI** — matrix-assisted laser desorption/ionization produces a spectrum at each raster position | Label-free mapping of many lipids, metabolites or peptides from one acquisition | Matrix deposition, ion suppression and adducts affect the map. Accurate mass alone can leave several candidate identities. | Spatial discovery of endogenous molecules with compatible ionization chemistry. [Caprioli et al. (1997)](https://pubmed.ncbi.nlm.nih.gov/9406525/), [MALDI imaging primer](https://doi.org/10.1038/s43586-026-00492-5) |
| **DESI-MSI** — in desorption electrospray ionization, charged solvent droplets desorb molecules from the surface under ambient conditions | Direct surface sampling without applying a MALDI matrix | Solvent choice selects analytes. Spray footprint and lateral spreading limit spatial detail. | Ambient imaging of accessible metabolites and lipids with minimal sample preparation. [Wiseman et al. (2006)](https://doi.org/10.1002/anie.200602449) |

## 4.2 Laser ablation rapid evaporative ionization mass spectrometry

**Principle and workflow.** LA-REIMS directs an infrared laser to successive positions. The ablation plume enters the ionization interface and the mass analyzer records the resulting ions. The laser footprint sets the sampling area, and enough ions must reach the detector at each position to distinguish a chemical feature from background.

| Method | Principle and added capability | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Fine-pixel LA-REIMS** | Infrared laser ablation supplies a plume to a rapid evaporative ionization MS interface. Raster scanning produces matrix-free ion maps with sampling pixels of a few micrometers. | Ablation consumes material. Smaller pixels reduce ion yield, and the effective spatial resolution also depends on the ablation footprint. | Fine-scale ambient metabolite and lipid imaging where matrix deposition is undesirable. [Fine-pixel LA-REIMS (2026)](https://doi.org/10.1038/s41467-026-79489-3) |

# 5. Spatial DNA, chromatin and joint molecular assays

A shared spatial barcode can link different molecular assays at the level of a pixel. When a pixel covers several cells, its joint profile can contain contributions from different cells. An imaging assay performed after spatial sequencing can provide finer protein localization, while the RNA retains the original sampling grid. On adjacent sections, registration instead establishes correspondence between structures in different physical specimens. [DBiT-seq](https://doi.org/10.1016/j.cell.2020.10.026), [DBiTplus](https://doi.org/10.1038/s41592-025-02948-0).

## 5.1 Slide-DNA-seq

**Principle and workflow.** Spatially barcode genomic fragments, align them to the reference genome, and summarize coverage in genomic intervals for each tissue position. This analysis has two independent scales: the genomic interval over which coverage supports a copy-number call and the tissue area over which spatial barcodes are pooled. Increasing either improves counting precision at the expense of detail along that axis.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Slide-DNA-seq** — tag genomic DNA fragments on a spatially indexed bead array and aggregate coverage across genomic intervals | Direct spatial evidence for copy-number differences | Sparse coverage limits fine alterations. Spatial mixing reduces contrast. | Mapping large copy-number alterations and spatial clone structure. [Slide-DNA-seq](https://doi.org/10.1038/s41586-021-04217-4) |

## 5.2 Spatial ATAC–RNA-seq and spatial CUT&Tag–RNA-seq

**Principle and workflow.** Attach a position label to chromatin-derived fragments and RNA-derived cDNA from the same section. With ATAC, transposase insertion sites report accessible DNA. With CUT&Tag, an antibody directs tagmentation toward chromatin bearing the selected mark. Align fragments to the genome and group both libraries by spatial address. The choice between assays depends on whether accessibility or a particular chromatin modification is the measurement of interest.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Spatial ATAC–RNA-seq** — accessible chromatin fragments and RNA receive common position labels | Links genome-wide accessibility to local expression | Sparse insertions per pixel often require aggregation, reducing spatial detail | Joint mapping of accessible regulatory regions and transcription. [Spatial epigenome–transcriptome co-profiling](https://doi.org/10.1038/s41586-023-05795-1) |
| **Spatial CUT&Tag–RNA-seq** — antibody-directed tagmentation profiles a selected histone mark alongside RNA | Adds mark-specific chromatin information to the expression map | Each mark requires a suitable antibody, and fragment yield varies with the target | Relating a selected histone modification to regional expression. [Spatial epigenome–transcriptome co-profiling](https://doi.org/10.1038/s41586-023-05795-1) |

## 5.3 Spatial-ATAC-Hi-C

**Readout.** Proximity-ligated DNA pairs report contacts between genomic loci. Tissue barcodes locate those contacts within the section, and the paired accessibility assay reports open chromatin. Genome coordinates identify the interacting loci. Slide coordinates identify where the contributing material was sampled.

| Method | Principle and added capability | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **Spatial-ATAC-Hi-C** | Couple chromatin contact capture and accessibility profiling to spatial indexing. The measurements link a tissue position with both genomic contact pairs and accessible loci. | Contact matrices are sparse at fine spatial scales. Aggregation trades local detail for genomic coverage. | Relating three-dimensional chromatin organization to accessibility across a section. [Spatial-ATAC-Hi-C (2026)](https://doi.org/10.1038/s41592-026-03217-4) |

## 5.4 DBiT-seq and DBiTplus

**Principle and workflow.** DBiT-seq delivers one set of molecular indexes along parallel channels and another across them. The index pair identifies the channel intersection. In the RNA–protein implementation, cDNA and antibody-derived tags share that address. DBiTplus preserves the section after cDNA retrieval for a separate protein imaging pass. This gives a finer protein image but requires alignment back to the RNA grid.

| Method and principle | Advantages | Limitations | Suitable uses |
| --- | --- | --- | --- |
| **DBiT-seq** — perpendicular barcode flows create a two-index address at every channel intersection | RNA and antibody-derived tags can be counted on the same spatial grid | Channel geometry fixes the sampling unit. Leakage and multicellular pixels reduce specificity. | Joint transcript and targeted protein profiles at matched positions. [DBiT-seq](https://doi.org/10.1016/j.cell.2020.10.026) |
| **DBiTplus** — retrieve barcoded cDNA before multiplex protein imaging | The same section supplies both RNA counts and protein morphology | Protein images and RNA pixels have different spatial units. Joint interpretation requires registration. | Combining a broad RNA survey with cell-resolved protein morphology on limited material. [DBiTplus (2026)](https://doi.org/10.1038/s41592-025-02948-0) |

For downstream processing of spatial measurements, see [Spatial Omics Analysis](05-SCS-04-Spatial_Omics_Analysis.md).

# References

> 1. Tian L, Chen F, Macosko EZ. [The expanding vistas of spatial transcriptomics](https://doi.org/10.1038/s41587-022-01448-2). *Nature Biotechnology* **41**, 773–782 (2023).
> 2. Bressan D, Battistoni G, Hannon GJ. [The dawn of spatial omics](https://doi.org/10.1126/science.abq4964). *Science* **381**, eabq4964 (2023).
> 3. Carstens JL, Krishnan SN, Rao A, et al. [Spatial multiplexing and omics](https://doi.org/10.1038/s43586-024-00330-6). *Nature Reviews Methods Primers* **4**, 54 (2024).
> 4. You Y, Fu Y, Li L, et al. [Systematic comparison of sequencing-based spatial transcriptomic methods](https://doi.org/10.1038/s41592-024-02325-3). *Nature Methods* **21**, 1743–1754 (2024).
> 5. Ozirmak Lermi N, Molina Ayala M, Hernandez S, et al. [Comparison of imaging based single-cell resolution spatial transcriptomics profiling platforms using formalin-fixed paraffin-embedded tumor samples](https://doi.org/10.1038/s41467-025-63414-1). *Nature Communications* **16**, 8499 (2025).
> 6. Cervilla S, Grases D, Perez E, et al. [A technical comparison of spatial transcriptomics platforms across six cancer types](https://doi.org/10.1186/s13059-026-03937-y). *Genome Biology* **27**, 22 (2026).
> 7. Spraggins JM, Hummon AB, Ellis SR, et al. [Matrix-assisted laser desorption/ionization imaging mass spectrometry](https://doi.org/10.1038/s43586-026-00492-5). *Nature Reviews Methods Primers* **6**, 44 (2026).
