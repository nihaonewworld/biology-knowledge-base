---
Title: Artificial Intelligence Virtual Cell
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2026-05-17
Modified: 2026-12-12
ai-usage: Original draft by author; text revised and expanded with the assistance of AI.
---
# Abstract

AI virtual cells aim to predict how molecular changes propagate through cells and tissues. Current models address different parts of this problem. Mechanistic simulations connect reactions to growth and division, pretrained encoders represent observed states, and perturbation models estimate how populations respond to interventions. This review examines the evidence for each capability. A shift in mean expression can reflect induction within cells or a change in the abundance of cell types. Likewise, distinct trajectories can lead to the same endpoint. Identifying which explanation is correct requires evidence about individual states, timing or ancestry. Independent benchmarks and functional studies illustrate when predictions add information beyond a simple baseline.

# 1. Introduction

A resting CD4 T cell can be recognized from its RNA profile. Predicting which transcripts will increase after interferon-β exposure requires a different kind of evidence. In a study of peripheral blood mononuclear cells from eight donors, Kang and colleagues measured both resting and stimulated populations. The scGen authors later withheld the stimulated CD4 T cells and asked whether responses in other cell types could predict the missing population. A further question, how long the response persists after interferon withdrawal, would require follow-up measurements. This sequence of questions illustrates the progression from **cell identification** to **response prediction** and then to **simulation over time**. [Kang et al. (2018)](https://doi.org/10.1038/nbt.4042), [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8).

An **AI virtual cell (AIVC)** is a proposed model that uses artificial intelligence to represent and simulate cellular behavior across molecular, cellular and tissue scales. Bunne and colleagues describe two building blocks. A *universal representation* encodes biological state across measurements and contexts. A *virtual instrument* uses that representation to answer a particular experimental question, such as estimating an unmeasured protein abundance or predicting a response to a drug. A *virtual cell world model* extends this idea by retaining a state that evolves as interventions and environmental conditions change. These proposals set out capabilities that can be tested separately. [Bunne et al. (2024)](https://doi.org/10.1016/j.cell.2024.11.015), [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042).

This review focuses on mammalian single-cell studies. Mechanistic simulations of bacterial cells provide a point of comparison because they make the connections between molecular processes, cell growth and division explicit. Across both approaches, the scope of a prediction depends on which quantities the model observes, which it must infer, and which independent measurements can test it. [Karr et al. (2012)](https://doi.org/10.1016/j.cell.2012.05.044), [Thornburg et al. (2026)](https://doi.org/10.1016/j.cell.2026.02.009), [Bunne et al. (2024)](https://doi.org/10.1016/j.cell.2024.11.015).

## 1.1 Cell state, context and response

**Cell state** includes molecular abundances, regulatory activity, organelle organization and other properties that affect future behavior. An assay records a subset of these properties. A gene-expression count depends on both the abundance of its transcript and the process by which the assay captures molecules. Even with paired RNA and surface-protein measurements, two cells with similar profiles may have different histories or future fates. [Lopez et al. (2018)](https://doi.org/10.1038/s41592-018-0229-2), [Gayoso et al. (2021)](https://doi.org/10.1038/s41592-020-01050-x), [Weinreb et al. (2020)](https://doi.org/10.1126/science.aaw3381).

**Context** includes cell type, donor, genotype, tissue neighborhood and culture conditions. The intervention adds a second set of variables, including its identity, dose, duration and sequence relative to earlier exposures. A model trained on several cell types exposed to one stimulus has evidence about variation across cell types. Evidence about variation across stimuli comes from experiments that vary the intervention. [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8), [Lotfollahi et al. (2023)](https://doi.org/10.15252/msb.202211517), [Tejada-Lapuerta et al. (2025)](https://doi.org/10.1038/s41592-025-02814-z).

| Biological question | Input at prediction time | Predicted quantity | Independent comparison |
| --- | --- | --- | --- |
| Which state is present? | Measured profile and a reference population | A state label or a continuous representation | Labels or markers in held-out specimens. [Kedzierska et al. (2025)](https://doi.org/10.1186/s13059-025-03574-x). |
| What would a second assay measure? | RNA and, during training, paired measurements | Protein abundance or accessibility at a genomic region | The withheld modality in genuinely paired cells. [Gayoso et al. (2021)](https://doi.org/10.1038/s41592-020-01050-x), [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9). |
| How does a population respond? | Control cells, context and perturbation | Gene-wise effects or a distribution of treated profiles | Matched treated replicates, including cell-state frequencies. [Bunne et al. (2023)](https://doi.org/10.1038/s41592-023-01969-x), [Adduri et al. (2026)](https://doi.org/10.1016/j.cell.2026.07.052). |
| What will these cells become? | Starting profiles, sampling times and optionally lineage information | Probabilities of reaching particular fates | Descendant composition of independently tracked clones. [Weinreb et al. (2020)](https://doi.org/10.1126/science.aaw3381), [Yeo et al. (2021)](https://doi.org/10.1038/s41467-021-23518-w). |
| How does the response depend on earlier events? | Initial state and a sequence of interventions | A trajectory of molecular or functional readouts | Intermediate observations and outcomes under a withheld schedule. [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042), [Osakwe et al. (2026)](https://doi.org/10.1093/bioinformatics/btag414). |

A mean response can conceal a change in population composition. Consider a marker with an abundance of 2 in state A and 6 in state B. If 75% of cells occupy A, the population mean is 3. Raising expression by 2 in both states increases the mean to 5. The same mean results if the fraction of B rises from 25% to 75% while expression within each state stays fixed. Separating these possibilities requires both state proportions and measurements within states. Distinguishing selective survival from a change of state also requires information about cell loss or ancestry. [Weinreb et al. (2020)](https://doi.org/10.1126/science.aaw3381), [Zhang et al. (2026)](https://doi.org/10.1016/j.cell.2026.08.035).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/population-means.png" alt="Three distributions compare marker abundance in two cell states. Both treated populations have a mean of five." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 1.</strong> An increase in the population mean can arise in two ways. In the middle panel, both states gain two units of marker expression. In the right panel, the high-expressing state becomes more abundant. The dashed lines mark the means. Illustrative values.
    </figcaption>
</figure>

## 1.2 Development timeline

Dates refer to online journal publication where available, otherwise to the journal issue or the dated event indicated. Citations use the issue year. The timeline distinguishes experimental datasets, model reports, proposed frameworks and independent evaluations. Literature and project reports were reviewed through 12 December 2026.

| Date | Method or milestone | Contribution |
| --- | --- | --- |
| 2012-07-20 | **Whole-cell simulation** | Coupled 28 process models through a shared description of a bacterial cell. [Karr et al. (2012)](https://doi.org/10.1016/j.cell.2012.05.044). |
| 2016-12-15 | **Perturb-seq** | Linked pooled genetic perturbations to RNA profiles of individual cells. [Dixit et al. (2016)](https://doi.org/10.1016/j.cell.2016.11.038). |
| 2018-11-30 | scVI | Estimated latent cellular variation while modeling count noise and technical covariates. [Lopez et al. (2018)](https://doi.org/10.1038/s41592-018-0229-2). |
| 2019-01-31 | Waddington-OT | Linked successive samples during reprogramming through probabilistic ancestry. [Schiebinger et al. (2019)](https://doi.org/10.1016/j.cell.2019.01.006). |
| 2019-07-29 | **scGen** | Transferred a latent expression shift to a cell type whose treated profiles were withheld. [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8). |
| 2019-08-08 | Combinatorial Perturb-seq | Measured how paired gene activations depart from the effects of the individual activations. [Norman et al. (2019)](https://doi.org/10.1126/science.aax4438). |
| 2019-12-05 | sci-Plex | Linked compound and dose information to single-cell profiles across three cell lines. [Srivatsan et al. (2020)](https://doi.org/10.1126/science.aax6234). |
| 2020-01-23 | Lineage tracing with transcriptomics | Used shared barcodes to relate an early state to the fates of its clonal relatives. [Weinreb et al. (2020)](https://doi.org/10.1126/science.aaw3381). |
| 2020-07-24 | Mechanistic cross-validation | Tested whether measurements from different sources were compatible with observed bacterial growth. [Macklin et al. (2020)](https://doi.org/10.1126/science.aav3751). |
| 2021-05-28 | PRESCIENT | Simulated stochastic differentiation and compared predicted fate biases with lineage data. [Yeo et al. (2021)](https://doi.org/10.1038/s41467-021-23518-w). |
| 2022-06-09 | Genome-scale Perturb-seq | Expanded genetic perturbation profiling to more than 2.5 million human cells. [Replogle et al. (2022)](https://doi.org/10.1016/j.cell.2022.05.013). |
| 2023-05-08 | Compositional perturbation autoencoder (CPA) | Combined representations of a basal state, treatment and covariates to predict new conditions. [Lotfollahi et al. (2023)](https://doi.org/10.15252/msb.202211517). |
| 2023-05-31 | **Geneformer** | Used large-scale transcriptome pretraining to prioritize gene functions and candidate regulators. [Theodoris et al. (2023)](https://doi.org/10.1038/s41586-023-06139-9). |
| 2023-06-29 | MultiVI | Integrated paired and unpaired RNA and chromatin accessibility data. [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9). |
| 2023-08-17 | GEARS | Used gene relationships to predict responses to single and combined genetic perturbations. [Roohani et al. (2024)](https://doi.org/10.1038/s41587-023-01905-6). |
| 2023-09-28 | CellOT | Learned maps between separately sampled control and treated populations. [Bunne et al. (2023)](https://doi.org/10.1038/s41592-023-01969-x). |
| 2024-01-26 | scPerturb | Harmonized 44 perturbation datasets and compared distributions of cellular responses. [Peidli et al. (2024)](https://doi.org/10.1038/s41592-023-02144-y). |
| 2024-02-26 | scGPT | Adapted a pretrained expression model to annotation, multimodal integration and perturbation prediction. [Cui et al. (2024)](https://doi.org/10.1038/s41592-024-02201-0). |
| 2024-06-06 | scFoundation | Incorporated sequencing depth into pretraining over a broad gene vocabulary. [Hao et al. (2024)](https://doi.org/10.1038/s41592-024-02305-7). |
| 2024-06-13 | CellRank 2 | Combined several kinds of evidence in a common framework for probabilistic fate mapping. [Weiler et al. (2024)](https://doi.org/10.1038/s41592-024-02303-9). |
| 2024-12-12 | **AI virtual cell perspective** | Proposed shared representations and virtual instruments across biological scales. [Bunne et al. (2024)](https://doi.org/10.1016/j.cell.2024.11.015). |
| 2025-01-22 | moscot | Extended optimal transport to large developmental atlases, spatial measurements and multimodal profiles. [Klein et al. (2025)](https://doi.org/10.1038/s41586-024-08453-2). |
| 2025-04-18 | Independent embedding benchmark | Compared frozen Geneformer and scGPT embeddings with established single-cell analysis methods. [Kedzierska et al. (2025)](https://doi.org/10.1186/s13059-025-03574-x). |
| 2025-05-20 | CellFM | Examined transfer from a corpus of 100 million human cells. [Zeng et al. (2025)](https://doi.org/10.1038/s41467-025-59926-5). |
| 2025-08-04 | **Linear and additive benchmarks** | Evaluated deep models against simple predictors on held-out single and double perturbations. [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6). |
| 2025-08-25 | Systema | Quantified shared shifts across interventions and tested whether models retained perturbation identity. [Viñas Torné et al. (2026)](https://doi.org/10.1038/s41587-025-02777-8). |
| 2025-09-02 | MorphDiff | Conditioned image generation on transcriptional responses to perturbations. [Wang et al. (2025)](https://doi.org/10.1038/s41467-025-63478-z). |
| 2025-10-30 | Nicheformer | Used spatial and dissociated profiles to predict properties of a cell's neighborhood. [Tejada-Lapuerta et al. (2025)](https://doi.org/10.1038/s41592-025-02814-z). |
| 2025-12-11 | Generalization benchmark | Compared 27 methods across 29 datasets, distinguishing transfer to new cell contexts from transfer to new perturbations. [Wei et al. (2026)](https://doi.org/10.1038/s41592-025-02980-0). |
| 2026-02-05 | scLong | Modeled context across 27,874 gene inputs using a long-sequence encoder. [Bai et al. (2026)](https://doi.org/10.1038/s41467-026-69102-y). |
| 2026-03-09 | **JCVI-syn3A simulation** | Integrated spatial organization, molecular kinetics, growth and division across a minimal bacterial cell cycle. [Thornburg et al. (2026)](https://doi.org/10.1016/j.cell.2026.02.009). |
| 2026-08-31 | State | Learned responses from sets of cells and evaluated recovery of intervention-specific expression changes. [Adduri et al. (2026)](https://doi.org/10.1016/j.cell.2026.07.052). |
| 2026-09-17 | Tahoe-100M | Reported a chemical perturbation atlas with transcriptional and population-level phenotypes. [Zhang et al. (2026)](https://doi.org/10.1016/j.cell.2026.08.035). |
| 2026-09-17 | Virtual cell world model review | Proposed a persistent state for simulating successive interventions and multiple readouts. [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042). |
| 2026-11-19 | Virtual Cell Challenge results | Reported performance on three test cell lines given their control profiles and target lists. [Arc Institute, 2026 report](https://arcinstitute.org/news/virtual-cell-challenge-2026-wrap-up). |

# 2. Experimental evidence for cell models

## 2.1 Observational and paired measurements

The unit of observation determines what a model can learn directly. In conventional single-cell RNA sequencing (scRNA-seq), a cell barcode groups captured transcripts. In CITE-seq, the same barcode can also connect the RNA profile to antibody-derived counts. In paired RNA and chromatin assays, each nucleus contributes a gene-expression profile and a set of accessible regions. These pairings constrain relationships across assays within an individual cell or nucleus. A treatment label shared by two separately profiled populations provides a weaker link, at the level of the condition. [Gayoso et al. (2021)](https://doi.org/10.1038/s41592-020-01050-x), [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9), [Wang et al. (2025)](https://doi.org/10.1038/s41467-025-63478-z).

| Experimental design | What is linked | Prediction it can test | Main ambiguity |
| --- | --- | --- | --- |
| Dissociated cell atlas | Expression, donor and cell annotations | Transfer of labels or embeddings | Composition and gene regulation can both vary across donors. [Kedzierska et al. (2025)](https://doi.org/10.1186/s13059-025-03574-x). |
| Paired RNA and antibody counts | Two readouts in the same cell | Prediction of measured surface proteins from RNA | Background binding and the selected antibody panel limit the comparison. [Gayoso et al. (2021)](https://doi.org/10.1038/s41592-020-01050-x). |
| Paired RNA and chromatin accessibility | Two readouts from one nucleus | Recovery of missing accessibility or expression | Sparse accessibility measurements leave uncertainty about individual regions. [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9). |
| Imaging-based spatial transcriptomics | A profile, a position and nearby cells | Neighborhood composition or tissue-region identity | Segmentation, panel design and neighborhood radius change the target. [Tejada-Lapuerta et al. (2025)](https://doi.org/10.1038/s41592-025-02814-z). |
| Parallel transcriptomic and imaging screens | A perturbation shared by separate samples | The distribution of morphologies under a condition | A given RNA profile has no unique matched image. [Wang et al. (2025)](https://doi.org/10.1038/s41467-025-63478-z). |

The companion notes describe how [single-cell assays](05-SCS-01-Single-cell_Omics_Technology.md) and [spatial assays](05-SCS-03-Spatial_Omics_Technology.md) generate these observations. For downstream handling of cell identities, counts and coordinates, see [single-cell analysis](05-SCS-02-Single-cell_Omics_Analysis.md) and [spatial analysis](05-SCS-04-Spatial_Omics_Analysis.md).

## 2.2 Genetic and chemical perturbation data

**Genetic perturbations.** Perturb-seq connects the identity of an assigned perturbation to a cell's transcriptome. Interference, activation and loss of function pose different biological questions. Even within one screen, cells assigned to the same target can vary in how strongly the target changes. A model evaluated on all assigned cells estimates a response averaged over that variability. Restricting analysis to cells with evidence of a strong response changes the population being studied. [Dixit et al. (2016)](https://doi.org/10.1016/j.cell.2016.11.038), [Replogle et al. (2022)](https://doi.org/10.1016/j.cell.2022.05.013), [Peidli et al. (2024)](https://doi.org/10.1038/s41592-023-02144-y).

**Chemical perturbations.** A compound can produce a common stress response and a more selective response that depends on dose and cell state. In a drug screen, a decline in the abundance of one population can change the average expression of the surviving cells. Recording cell abundance, viability and sampling time alongside expression helps distinguish these outcomes. A held-out dose, a new combination of known compounds and an entirely new compound require different sources of information. [Srivatsan et al. (2020)](https://doi.org/10.1126/science.aax6234), [Lotfollahi et al. (2023)](https://doi.org/10.15252/msb.202211517), [Zhang et al. (2026)](https://doi.org/10.1016/j.cell.2026.08.035).

| Study or collection | Documented coverage | Particularly informative comparison |
| --- | --- | --- |
| Interferon-β stimulation | Eight donors with matched stimulated and control blood-cell populations | Transfer across cell types versus transfer across people. [Kang et al. (2018)](https://doi.org/10.1038/nbt.4042), [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8). |
| Norman genetic interaction dataset | The independent benchmark used 100 single and 124 paired activation conditions in K562 cells | A pair's expression response relative to the sum of the single effects. [Norman et al. (2019)](https://doi.org/10.1126/science.aax4438), [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6). |
| Genome-scale Perturb-seq | More than 2.5 million human cells profiled under CRISPR interference (CRISPRi) | Shared and target-specific responses across a broad set of genes. [Replogle et al. (2022)](https://doi.org/10.1016/j.cell.2022.05.013). |
| sci-Plex | Approximately 650,000 transcriptomes from three cancer cell lines exposed to 188 compounds | Differences within a compound class and between cell lines. [Srivatsan et al. (2020)](https://doi.org/10.1126/science.aax6234). |
| scPerturb | 44 harmonized datasets with RNA, protein or epigenomic readouts in the published collection | Sensitivity of distributional effects to sequencing depth and cell number. [Peidli et al. (2024)](https://doi.org/10.1038/s41592-023-02144-y). |
| Tahoe-100M | Approximately 100 million transcriptomes from 50 cancer cell lines across 1,100 drug–dose conditions | Changes in expression, proliferation and cytotoxicity under the same treatment. The condition count includes dose levels. [Zhang et al. (2026)](https://doi.org/10.1016/j.cell.2026.08.035). |

**Replication and study design.** Additional cells from one culture increase precision for that culture. Independent donors or independently treated cultures support inference about variation between biological samples. In a paired donor study, RNA counts can be aggregated within donor, cell type and condition to form pseudobulk profiles. The paired analysis then estimates the treatment contrast across donors. When all treated samples were processed in one batch and all controls in another, the data alone cannot identify separate batch and treatment effects. [Squair et al. (2021)](https://doi.org/10.1038/s41467-021-25960-2), [Kang et al. (2018)](https://doi.org/10.1038/nbt.4042).

## 2.3 Time courses, lineage tracing and repeated measurements

A conventional time course samples different cells at successive times. A lineage barcode can link relatives across those samples, while live imaging preserves the identity of a tracked cell over successive frames. Live-seq provides a third form of evidence. By sampling RNA while retaining viable cells, the authors obtained successive transcriptomes from individual cells, including adipose stromal cells before and after differentiation. These designs support progressively more specific tests of how an initial molecular state relates to a future phenotype. [Schiebinger et al. (2019)](https://doi.org/10.1016/j.cell.2019.01.006), [Weinreb et al. (2020)](https://doi.org/10.1126/science.aaw3381), [Chen et al. (2022)](https://doi.org/10.1038/s41586-022-05046-9).

Which measurements are missing matters as much as which are present. In a lineage experiment, the transcriptome of an early cell may be informative about its relatives' future fates even though the sampled cell itself is lost. In a movie, a division may be directly visible while the transcriptional events preceding division remain unobserved. The choice of validation data should follow the claimed outcome. [Weinreb et al. (2020)](https://doi.org/10.1126/science.aaw3381), [Copperman et al. (2026)](https://doi.org/10.1016/j.cels.2026.101567).

# 3. Mechanistic whole-cell simulation

## 3.1 Linking molecular processes through a shared state

**Principle.** A whole-cell simulator represents quantities that several processes use at once. Transcription changes the pool of RNA available for translation. Protein synthesis consumes resources and changes the abundance of enzymes that support metabolism. The rates of these coupled processes constrain how quickly a cell can accumulate material and divide. A simulator makes these dependencies explicit by defining the variables exchanged between its component models. [Karr et al. (2012)](https://doi.org/10.1016/j.cell.2012.05.044), [Macklin et al. (2020)](https://doi.org/10.1126/science.aav3751).

In the model of Karr and colleagues, 28 submodels describe distinct biological processes. During each time step they draw on shared cellular variables, and their updates determine the state available in the next step. Each submodel can use a mathematical description appropriate to its process. Agreement with a measured cell-cycle duration then tests whether the combined rates of many processes are mutually compatible. [Karr et al. (2012), Fig. 1](https://karr-lab.org/static/doc/papers/Karr2012.pdf#page=2).

**Testing consistency across studies.** Macklin and colleagues assembled a model of *Escherichia coli* using measurements collected across many studies. Combining the reported activities and abundances of ribosomes and RNA polymerases yielded too little synthetic capacity to explain observed growth. Such a discrepancy narrows the question to which measurements, parameter estimates or biological assumptions must be reconciled. This is one way a whole-cell simulation can generate a testable hypothesis even when its growth prediction fails. [Macklin et al. (2020)](https://doi.org/10.1126/science.aav3751).

## 3.2 Spatial organization and the cell cycle

The **JCVI-syn3A** study extended whole-cell modeling to the changing three-dimensional organization of a minimal bacterial cell over an approximately 100-minute cycle. Its simulations link information processing, metabolism and changes in cell geometry. Fluorescence imaging constrained aspects of growth. The authors compared molecular and cellular properties with measurements including mRNA half-lives, ribosome counts and doubling time. Comparing several readouts helps localize errors that a single growth curve could conceal. [Thornburg et al. (2026)](https://doi.org/10.1016/j.cell.2026.02.009), [Simulation repository](https://github.com/Luthey-Schulten-Lab/Minimal_Cell_4DWCM).

| Feature | Mechanistic whole-cell model | Learned perturbation-response model |
| --- | --- | --- |
| State variables | Defined molecular quantities and physical properties | Observed features or learned coordinates that summarize those features |
| How a response arises | Coupled process models update the state | A fitted mapping relates an intervention and a starting population to an outcome |
| Principal advantage | A change in one process can be followed through other explicitly connected processes | Information can be shared across many perturbations, cell types and studies |
| Main limitation | Missing reactions and uncertain rates can affect multiple outputs | The learned relationship may fail in an unfamiliar biological context |
| Informative test | Can one parameterization reproduce independent molecular and physiological measurements? [Macklin et al. (2020)](https://doi.org/10.1126/science.aav3751), [Thornburg et al. (2026)](https://doi.org/10.1016/j.cell.2026.02.009). | Can the model predict a withheld response more accurately than a matched baseline? [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6), [Wei et al. (2026)](https://doi.org/10.1038/s41592-025-02980-0). |

The two approaches can also be combined. For example, a learned model could estimate a poorly measured rate and a mechanistic model could propagate that estimate to a cellular phenotype. A test of this design would compare the rate with a direct measurement and the downstream phenotype with a separate observation. An accurate phenotype alone could result from compensating errors in several rates. [Macklin et al. (2020)](https://doi.org/10.1126/science.aav3751), [Bunne et al. (2024)](https://doi.org/10.1016/j.cell.2024.11.015).

# 4. Representation learning and single-cell foundation models

## 4.1 scVI, totalVI and MultiVI

A **variational autoencoder (VAE)** learns an encoder that estimates a distribution over latent states for each observation and a decoder that relates those states to measurements. The observation model matters. RNA counts, antibody-derived tags and chromatin accessibility differ in how they are generated and in the sources of technical variation that influence them. [Lopez et al. (2018)](https://doi.org/10.1038/s41592-018-0229-2), [Gayoso et al. (2021)](https://doi.org/10.1038/s41592-020-01050-x), [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9).

**scVI.** The original single-cell variational inference model treats gene counts as noisy observations of a latent expression state. It accounts for library size and batch in a count model, with a zero-inflated negative binomial formulation in the original paper. Its inferred state can support integration, visualization and differential analysis. The model also supplies a useful comparison for large pretrained encoders because it can learn directly from the dataset being studied. [Lopez et al. (2018)](https://doi.org/10.1038/s41592-018-0229-2), [Kedzierska et al. (2025)](https://doi.org/10.1186/s13059-025-03574-x), [scvi-tools](https://scvi-tools.org/), [implementation](https://github.com/scverse/scvi-tools).

**totalVI.** In CITE-seq, antibody-derived counts include signal from background binding as well as from the proteins of interest. totalVI shares a latent state between the RNA and protein observations while modeling protein background separately. A cell with few counts for a surface marker may reflect low expression or poor separation from background. The fitted distribution provides a way to describe that ambiguity. [Gayoso et al. (2021)](https://doi.org/10.1038/s41592-020-01050-x).

**MultiVI.** A paired RNA and chromatin accessibility experiment provides cells in which the two modalities can be related directly. MultiVI uses modality-specific encoders and combines their information in a shared representation. RNA-only and accessibility-only cells can then contribute to the same analysis. The RNA decoder estimates gene expression, and the accessibility decoder estimates the probability that a genomic region is accessible. [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/multivi.png" alt="Separate RNA and chromatin accessibility encoders feed a shared latent state and two assay-specific decoders." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 2.</strong> MultiVI accepts RNA, chromatin accessibility, or both. The decoders return a mean expression level for a gene and an accessibility probability for a region. <a href="https://www.nature.com/articles/s41592-023-01909-9/figures/1">Ashuach et al. (2023), Fig. 1</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

**Testing imputation.** For a cell with measured RNA and chromatin accessibility, hide one modality and compare its prediction against the withheld measurement. A stricter split withholds all paired examples from a particular cell population. In the second case the model must transfer the relationship between assays to a new population. A downstream analysis that correlates imputed accessibility with the RNA used to predict it reuses the same evidence. Directly paired observations provide an independent check on that relationship. [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9).

## 4.2 Representing a cell as a sequence of genes

A **single-cell foundation model** learns representations from a large corpus of profiles during pretraining and reuses them across several downstream tasks. A transformer requires a rule for converting an expression profile into a sequence or set of inputs. A gene can be represented by its identity, its rank within the cell, a numerical expression value or a combination of these. Self-attention allows the representation of a gene to depend on the other genes present in the input. The meaning of that context depends on how the model chooses, orders and scales its genes. [Theodoris et al. (2023)](https://doi.org/10.1038/s41586-023-06139-9), [Cui et al. (2024)](https://doi.org/10.1038/s41592-024-02201-0), [Hao et al. (2024)](https://doi.org/10.1038/s41592-024-02305-7), [Bai et al. (2026)](https://doi.org/10.1038/s41467-026-69102-y).

| Original publication | Corpus and model scale reported in the paper | Input or learning objective | What that choice permits |
| --- | --- | --- | --- |
| Geneformer | About 30 million human transcriptomes | Ranks genes after scaling each by a corpus reference and learns to recover masked identities | Compares a gene's context across cell states. Two profiles with the same scaled rank order give the same sequence. [Theodoris et al. (2023)](https://doi.org/10.1038/s41586-023-06139-9), [Model](https://huggingface.co/ctheodoris/Geneformer). |
| scGPT | More than 33 million cells | Combines gene identity with expression values and uses masked expression prediction | Reuses learned representations for expression prediction, integration and annotation after task adaptation. [Cui et al. (2024)](https://doi.org/10.1038/s41592-024-02201-0), [Code](https://github.com/bowang-lab/scgpt). |
| scFoundation | More than 50 million human profiles, approximately 20,000 genes and 100 million parameters | Uses an asymmetric encoder and decoder with depth-aware pretraining | Studies how recovery of expression depends on read depth. [Hao et al. (2024)](https://doi.org/10.1038/s41592-024-02305-7), [Code](https://github.com/biomap-research/scFoundation). |
| CellFM | 100 million human cells and 800 million parameters | Learns contextual gene and cell representations from a large transcriptomic corpus | Supports downstream studies of gene function, cell labels and perturbation effects. [Zeng et al. (2025)](https://doi.org/10.1038/s41467-025-59926-5), [Code](https://github.com/biomed-AI/CellFM). |
| scLong | 48 million cells, 27,874 gene inputs and approximately one billion parameters | Combines Gene Ontology information, numerical expression and a long-sequence encoder | Allows genes outside a short list of highly expressed features to enter the same context. [Bai et al. (2026)](https://doi.org/10.1038/s41467-026-69102-y), [Code](https://github.com/BaiDing1234/scLong). |
| Nicheformer | More than 110 million human and mouse cells, including about 53 million spatial profiles | Pretrains on dissociated and image-based spatial transcriptomes | Supports prediction of the tissue region and the cell types surrounding an index cell. [Tejada-Lapuerta et al. (2025)](https://doi.org/10.1038/s41592-025-02814-z), [Code](https://github.com/theislab/nicheformer). |

These scales describe particular publications. Training corpus size counts profiles, vocabulary size counts possible gene inputs, and parameter count describes the model. None of these quantities measures how many independent interventions, donors or cell types are represented. Later checkpoints may also have different gene vocabularies and training corpora. [Theodoris et al. (2023)](https://doi.org/10.1038/s41586-023-06139-9), [Cui et al. (2024)](https://doi.org/10.1038/s41592-024-02201-0), [Bai et al. (2026)](https://doi.org/10.1038/s41467-026-69102-y), [Geneformer model card](https://huggingface.co/ctheodoris/Geneformer).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/sclong.png" alt="Gene identity, expression value and contextual encoding in the scLong model." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 3.</strong> The scLong model combines gene annotations with measured expression before contextual encoding. Its input spans 27,874 genes. <a href="https://www.nature.com/articles/s41467-026-69102-y/figures/1">Bai et al. (2026), Fig. 1</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

## 4.3 From pretraining to a biological prediction

**Geneformer.** Masking a gene during pretraining asks whether the other expressed genes help identify it. The authors also investigated how removing a gene from the input changed the representation of the remaining profile. This computational deletion provides a score for prioritizing candidates. The magnitude of a real perturbation, its timing and cellular compensation require experimental evidence. The cardiomyocyte study in section 8.1 illustrates how to test that score against a functional phenotype. [Theodoris et al. (2023)](https://doi.org/10.1038/s41586-023-06139-9).

**scGPT and scFoundation.** In expression reconstruction, the model has access to other measurements from the cell whose missing values it predicts. In a prospective perturbation task, the treated profile is precisely what is missing. The model must use information available before treatment together with a description of the intervention. A pretrained encoder can contribute to both tasks, but their training labels and tests differ. The scFoundation paper, for example, used gene context embeddings in a downstream perturbation predictor. Its measured performance therefore describes the combined system. [Cui et al. (2024)](https://doi.org/10.1038/s41592-024-02201-0), [Hao et al. (2024)](https://doi.org/10.1038/s41592-024-02305-7), [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6).

**Where transfer enters.** Applying a frozen representation directly tests what the model has learned during pretraining. Training a linear readout on the frozen vectors tests which labels can be recovered with a simple supervised mapping. Fine-tuning also adapts the encoder. A useful comparison holds the downstream data, split and prediction head constant and varies the representation. A model initialized without pretraining can help isolate how much the pretrained weights contribute. [Kedzierska et al. (2025)](https://doi.org/10.1186/s13059-025-03574-x), [Tejada-Lapuerta et al. (2025)](https://doi.org/10.1038/s41592-025-02814-z).

In a zero-shot evaluation, Kedzierska and colleagues found that selecting highly variable genes and using established integration methods such as scVI or Harmony could outperform the tested Geneformer and scGPT embeddings on cell-type separation. Some evaluation data also overlapped the scGPT pretraining corpus. Both the availability of the evaluation profiles during pretraining and the supervision supplied downstream affect how a transfer result should be interpreted. [Kedzierska et al. (2025)](https://doi.org/10.1186/s13059-025-03574-x).

## 4.4 Spatial context and tissue dynamics

**Nicheformer.** A cell's RNA profile can contain information about signals it receives from surrounding cells. The Nicheformer study defined a neighborhood around an index cell on a tissue section. The number of nearby cells describes local density and their cell-type proportions describe composition. A predictor trained with these spatial labels can estimate neighborhood properties for dissociated cells. Several tissue locations can have the same composition, so the predicted neighborhood leaves the original coordinates ambiguous. [Tejada-Lapuerta et al. (2025)](https://doi.org/10.1038/s41592-025-02814-z).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/nicheformer.png" alt="A radius around an index cell defines the neighborhood whose cell-type proportions Nicheformer predicts." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 4.</strong> Changing the neighborhood radius changes the prediction target. Panel a defines the local composition, and subsequent panels compare predictions across tissues and spatial scales. <a href="https://www.nature.com/articles/s41592-025-02814-z/figures/5">Tejada-Lapuerta et al. (2025), Fig. 5</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

Two spatial tests address different sources of variation. Randomly withholding cells from a section allows the training and test neighborhoods to overlap. Holding out complete sections or donors tests transfer to new tissue. A useful baseline predicts the average neighborhood of the same cell type, since marker genes alone can make tissue regions partly predictable. The remaining question is how much local variation within that type the model can recover. [Tejada-Lapuerta et al. (2025)](https://doi.org/10.1038/s41592-025-02814-z).

**From spatial association to population change.** One-shot tissue dynamics reconstruction (OSDR) uses spatial measurements of cell identity and a division marker to estimate how local composition relates to cell division. A model of cell gains and losses then converts those estimates into changes in population size. Its predictions depend on assumptions about cell loss and movement that a static section constrains only indirectly. This differs from estimating which cells occupy a neighborhood at the moment of measurement. [Somer et al. (2026)](https://doi.org/10.1038/s41586-025-09876-1).

# 5. Predicting responses to perturbations

A perturbation-response model receives a starting population, an intervention and a context. Its output may be a mean change, a new set of cell profiles or a distribution over images. These choices determine the use of a prediction. Ranking targets by a transcriptional signature needs a score for each target. Estimating the frequency of a rare responder requires predictions that preserve the distribution of responses within a population. [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8), [Bunne et al. (2023)](https://doi.org/10.1038/s41592-023-01969-x), [Adduri et al. (2026)](https://doi.org/10.1016/j.cell.2026.07.052), [Wang et al. (2025)](https://doi.org/10.1038/s41467-025-63478-z).

| Question | Representative approach | Information needed for transfer | Comparison that tests the approach |
| --- | --- | --- | --- |
| How will another cell type respond to a familiar stimulus? | scGen | The stimulus in other types and untreated cells of the target type | Transfer of the average expression change in the original gene space. [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8). |
| What happens at a new dose or with a new combination? | CPA | Responses to the constituent interventions and their doses | Interpolation between measured doses or addition of single effects on a stated scale. [Lotfollahi et al. (2023)](https://doi.org/10.15252/msb.202211517). |
| What if the target has never been perturbed in training? | GEARS | Relations between the new target and measured targets | A linear predictor using the same gene features. [Roohani et al. (2024)](https://doi.org/10.1038/s41587-023-01905-6), [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6). |
| How heterogeneous is the response? | CellOT or conditional flow matching | Control and treated distributions across source conditions | State frequencies, distributional distances and variation within states. [Bunne et al. (2023)](https://doi.org/10.1038/s41592-023-01969-x), [Abir et al. (2026)](https://doi.org/10.1093/nargab/lqag087). |
| What response transfers to a new cellular context? | State or statistical transfer | Control cells in the new context and training screens in other contexts | Transfer of the same perturbation's measured effect from a source context. [Adduri et al. (2026)](https://doi.org/10.1016/j.cell.2026.07.052), [Arc Institute (2026)](https://arcinstitute.org/news/virtual-cell-challenge-2026-wrap-up). |
| How does a transcriptional response relate to cell appearance? | MorphDiff | Matched perturbation identities across expression and imaging datasets | Image features and their distributions under withheld treatments. [Wang et al. (2025)](https://doi.org/10.1038/s41467-025-63478-z). |

## 5.1 scGen and transfer of a shared response

**Principle and workflow.** In scGen, a VAE maps expression profiles into a latent space. A shift estimated in that space represents the response to a particular stimulus. The decoder maps the shifted cells back to gene expression. [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8), [scGen implementation](https://github.com/theislab/scgen).

1. Estimate the average difference between stimulated and control embeddings in the cell types with both conditions available.
2. Add that difference to the embeddings of untreated cells from the held-out type.
3. Decode their expression profiles and compare the predicted population with the withheld stimulated cells.

**Interpretation.** In the interferon-β example, the authors compared both mean expression and the distribution of *ISG15* in stimulated CD4 T cells. The learned shift borrows information from other blood-cell populations. A gene induced across many cell types can transfer well even if the model misses genes whose response is specific to CD4 T cells. Comparing shared response genes with cell-type-specific genes helps distinguish these two capabilities. [Kang et al. (2018)](https://doi.org/10.1038/nbt.4042), [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8).

## 5.2 CPA and composition of perturbations

The **compositional perturbation autoencoder** represents a cell through a basal component, the applied interventions and experimental covariates. During training it seeks a basal representation from which treatment and covariate identities are difficult to recover. Dose-dependent functions scale the perturbation embeddings. The resulting components are added in latent space and a nonlinear decoder predicts expression. Addition in latent space therefore permits nonadditive behavior in the decoded genes. [Lotfollahi et al. (2023)](https://doi.org/10.15252/msb.202211517), [CPA implementation](https://github.com/theislab/CPA).

**What can be composed?** A pair of familiar compounds supplies two learned embeddings. An unmeasured dose of one compound uses a learned dose function, with a stronger assumption when the requested dose lies outside the measured range. A new molecular identity poses another problem. A model that has only a lookup table of drug identities lacks an entry for that compound. A chemical encoder provides a possible connection to previously measured molecules. [Lotfollahi et al. (2023)](https://doi.org/10.15252/msb.202211517).

This distinction affects dataset splitting. A random split of drug–dose labels may put the same compound at adjacent doses on opposite sides of the split. For a claim about an unseen compound, all of its doses and occurrences in training combinations must be accounted for. The choice between these tests follows directly from the intended prediction. [Srivatsan et al. (2020)](https://doi.org/10.1126/science.aax6234), [Lotfollahi et al. (2023)](https://doi.org/10.15252/msb.202211517), [Wei et al. (2026)](https://doi.org/10.1038/s41592-025-02980-0).

## 5.3 GEARS and genetic interactions

**Graph-enhanced gene activation and repression simulator (GEARS)** learns different representations for a gene as a measured feature and as the target of a perturbation. A coexpression graph allows measured genes to share information. A second graph connects perturbation targets through shared Gene Ontology annotations. The model combines information about the target or targets with the starting profile and predicts changes across genes. [Roohani et al. (2024)](https://doi.org/10.1038/s41587-023-01905-6), [GEARS implementation](https://github.com/snap-stanford/GEARS).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/gears.png" alt="The GEARS architecture uses a gene coexpression graph and a graph derived from shared functional annotations." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 5.</strong> GEARS combines information about the genes being measured with information about the intervention. Panel b separates the two graphs and shows where their representations enter the expression predictor. <a href="https://www.nature.com/articles/s41587-023-01905-6/figures/1">Roohani et al. (2024), Fig. 1</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

**Advantages and limitations.** Functional annotations provide information about a target with no measured training response. That advantage depends on how well the target is annotated and whether its neighbors have relevant effects in the cell being studied. For a new pair, both, one or neither of its constituent targets may have been perturbed individually in training. These three settings give the model different information about the expected response and require different baselines. [Roohani et al. (2024)](https://doi.org/10.1038/s41587-023-01905-6), [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6), [Viñas Torné et al. (2026)](https://doi.org/10.1038/s41587-025-02777-8).

## 5.4 CellOT and conditional flow matching

**CellOT.** Conventional scRNA-seq consumes the profiled cells. If the control and treated samples contain different cells, many assignments between the two populations are compatible with the data. Optimal transport selects a correspondence by minimizing a specified cost of moving probability mass. CellOT learns a map that favors small changes in the chosen feature space and applies the learned map to new control cells. The cost function supplies information about correspondences that the experiment leaves undetermined. [Bunne et al. (2023)](https://doi.org/10.1038/s41592-023-01969-x), [CellOT implementation](https://github.com/bunnech/cellot).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/cellot.png" alt="CellOT learns a map from untreated to treated distributions, then applies it to control cells from another sample." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 6.</strong> In CellOT, the arrows represent inferred correspondences. Panel d shows how a map learned for a particular intervention transfers to control cells from a new sample. <a href="https://www.nature.com/articles/s41592-023-01969-x/figures/1">Bunne et al. (2023), Fig. 1</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

Consider two equally abundant starting states and two equally abundant endpoints. Assigning the first state to the first endpoint or swapping the assignments gives the same final frequencies. A transport cost may prefer one solution. An independently measured lineage or repeated observation can test whether that preference describes what the cells actually did. A further complication arises when one population expands while another dies. Normalized frequencies alone omit the change in total population size. [Schiebinger et al. (2019)](https://doi.org/10.1016/j.cell.2019.01.006), [Weinreb et al. (2020)](https://doi.org/10.1126/science.aaw3381), [Chen et al. (2022)](https://doi.org/10.1038/s41586-022-05046-9).

**Conditional flow matching.** A flow model describes movement through a sequence of intermediate distributions by learning a vector field. CFM-GP, for example, conditions that field on cell type while mapping control expression profiles toward perturbed profiles. If the training data provide only initial and final distributions, the position along the mathematical path has no experimental time calibration. Comparing intermediate predictions with cells collected at known times is an additional test. [Abir et al. (2026)](https://doi.org/10.1093/nargab/lqag087), [Zhang et al. (2024)](https://doi.org/10.1093/bioinformatics/btae393), [Osakwe et al. (2026)](https://doi.org/10.1093/bioinformatics/btag414).

## 5.5 State and population-level prediction

**State Embedding (SE)** learns a representation of individual cells from observational data. The published State study reports pretraining on 167 million cells. **State Transition (ST)** uses information from sets of cells to predict perturbation effects across populations. An observed set of controls provides information about the mixture of states in the starting sample. The treated set supplies an endpoint distribution even when there is no measured control–treated pairing for individual cells. [Adduri et al. (2026)](https://doi.org/10.1016/j.cell.2026.07.052), [Arc model description](https://arcinstitute.org/tools/state), [State implementation](https://github.com/ArcInstitute/state).

The authors reported an improvement of more than 30% in discrimination of perturbation effects on large datasets relative to the baselines in their study. Discrimination asks whether a prediction is more consistent with its own intervention than with competing interventions. To evaluate gene recovery, one must separately assess which genes change, in which direction and by how much. [Adduri et al. (2026)](https://doi.org/10.1016/j.cell.2026.07.052), [Cell-Eval](https://github.com/ArcInstitute/cell-eval).

## 5.6 MorphDiff and prediction across modalities

**MorphDiff** conditions a latent diffusion model on gene-expression information to generate cell images. In its genetic perturbation example, the authors matched five-channel Cell Painting images of U2OS cells to bulk L1000 expression profiles using the cell line and perturbation identity. A model given this expression measurement addresses the question of what morphology accompanies a transcriptional response. Forecasting an image from treatment identity alone would also require predicting or otherwise supplying that transcriptional response. [Wang et al. (2025)](https://doi.org/10.1038/s41467-025-63478-z).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/morphdiff.png" alt="Experimental Cell Painting images and generated images alongside quantitative comparisons for held-out perturbations." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 7.</strong> MorphDiff generates candidate morphologies. Panel a shows an example for SREBF1, while the other panels assess properties of predicted and measured images across perturbations. <a href="https://www.nature.com/articles/s41467-025-63478-z/figures/2">Wang et al. (2025), Fig. 2</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

The appropriate unit of comparison follows the pairing. A predicted image may reproduce the distribution of nuclear area or mitochondrial texture across a condition while any particular generated cell has many possible experimental counterparts. A comparison against a unique future image of one cell requires tracking that cell. Live-cell movies provide a complementary source of evidence for that question. [Wang et al. (2025)](https://doi.org/10.1038/s41467-025-63478-z), [Copperman et al. (2026)](https://doi.org/10.1016/j.cels.2026.101567).

# 6. Cell dynamics and virtual cell world models

## 6.1 From snapshots to probabilities of fate

**Waddington-OT.** A time series of differentiating cells supplies a distribution of states at each collection time. Waddington-OT estimates likely relationships between successive distributions and allows for differences in growth and loss. The estimated couplings can be composed to trace a later population back to possible progenitors. This is particularly useful when several early states could lead to the same later phenotype. [Schiebinger et al. (2019)](https://doi.org/10.1016/j.cell.2019.01.006).

**CellRank 2.** A transition matrix assigns probabilities to possible moves between cells representing nearby states. Different sources of direction, including pseudotime, experimental time and RNA dynamics, can contribute to the matrix. CellRank identifies terminal populations and estimates the probability that an earlier state eventually reaches each one. These probabilities depend on the assumed transitions and the choice of terminal populations. An ordered trajectory can describe progress toward a fate even when its spacing has no interpretation in hours. [Weiler et al. (2024)](https://doi.org/10.1038/s41592-024-02303-9).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/cellrank2.png" alt="CellRank 2 uses one or more kernels to construct a transition matrix and estimate cell fates." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 8.</strong> CellRank 2 separates the evidence used to assign local transition probabilities from the calculation of terminal states and fate probabilities. <a href="https://www.nature.com/articles/s41592-024-02303-9/figures/1">Weiler et al. (2024), Fig. 1</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

**moscot.** Optimal transport can incorporate expression, chromatin and physical position when matching cells across time or space. Klein and colleagues reconstructed developmental trajectories from 1.7 million mouse embryonic cells sampled at 20 time points. In a separate pancreas study they used paired RNA and accessibility to investigate where endocrine lineages diverge. The former example tests the scale at which populations can be coupled. The latter leads to a specific regulatory hypothesis examined in section 8.2. [Klein et al. (2025)](https://doi.org/10.1038/s41586-024-08453-2).

## 6.2 Forecasting expression at an unmeasured time

| Method | Representation of change | Useful validation | Main limitation |
| --- | --- | --- | --- |
| PRESCIENT | Stochastic trajectories driven by a learned potential, with proliferation taken into account | Compare predicted progenitor fate biases with the observed fates of clonal relatives. [Yeo et al. (2021)](https://doi.org/10.1038/s41467-021-23518-w). | A trajectory is one realization of the model and depends on assumptions about growth and the underlying dynamics. |
| scNODE | A VAE encodes profiles, a neural ordinary differential equation advances the latent state, and a decoder predicts expression | Hide a complete time point, then compare expression distributions and state frequencies. [Zhang et al. (2024)](https://doi.org/10.1093/bioinformatics/btae393). | Interpolation between observed times provides less evidence for forecasting beyond the last sample. |
| MMIST | Time-lapse measurements of morphology and motility are linked to snapshot transcriptomes | Compare inferred expression with independent RNA measurements during changes of cell state. [Copperman et al. (2026)](https://doi.org/10.1016/j.cels.2026.101567). | A cell's shape and motion are observed continuously in the movie. Intermediate RNA profiles are inferred. |

In a benchmark of ten methods on eight datasets, scTimeBench scored agreement with a held-out time point, coherence of the inferred representation and preservation of lineage relationships. Several methods forecast expression well while recovering lineage relationships poorly. An accurately predicted mixture of terminal cell types still leaves open which progenitors produced each type. [Osakwe et al. (2026)](https://doi.org/10.1093/bioinformatics/btag414).

## 6.3 Persistent state and intervention history

Xing and Song propose a **virtual cell world model (VCWM)** that retains an internal state as a cell responds to interventions. In a simple state-space formulation, let $z_t$ denote the state at time $t$, $u_t$ the intervention during the next interval and $c_t$ the surrounding context. A transition model specifies the distribution of the next state. A measurement model for modality $m$ specifies which observations that state could generate. [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042).

$$
z_{t+\Delta t} \sim P_\theta(\,\cdot\mid z_t,u_t,c_t,\Delta t), \qquad
x^{(m)}_{t+\Delta t} \sim P_{\phi_m}(\,\cdot\mid z_{t+\Delta t}).
$$

Repeated prediction uses each simulated state as the starting point for the next interval. This creates a practical test of memory. Two cells can have similar measured RNA at the end of a stimulus and different subsequent responses because their protein abundances or chromatin states differ. If the representation discards those differences, even an accurate endpoint predictor can give the same recovery curve for both cells. Paired assays and repeated observations can constrain which information must persist in the state. [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9), [Chen et al. (2022)](https://doi.org/10.1038/s41586-022-05046-9), [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/response-recovery.png" alt="Two hypothetical responses reach the same endpoint at withdrawal and then recover at different rates." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 9.</strong> Both hypothetical models agree at the two marked observations. Sampling during recovery distinguishes rapid return to baseline from persistent activation. Time and response are illustrative.
    </figcaption>
</figure>

**What would count as evidence?** In the illustrative example, observations at baseline and withdrawal fit both curves. A later measurement tests the recovery prediction. Withholding the entire withdrawal schedule tests whether the model can apply what it learned to a changed input history. Repeating the forecast for several intervals without replacing simulated states with observed ones reveals whether small errors accumulate. A further test compares multiple readouts from the same predicted state, such as RNA recovery, protein persistence and the frequency of cells that resume division. [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042), [Osakwe et al. (2026)](https://doi.org/10.1093/bioinformatics/btag414), [Bunne et al. (2024)](https://doi.org/10.1016/j.cell.2024.11.015).

# 7. Evaluation and benchmarks

## 7.1 What is held out?

A random split of cells can place cells from the same donor, culture and treatment in both training and test sets. It measures how well the model predicts more cells under familiar conditions. Generalization to new donors, perturbations or combinations requires holding out the corresponding unit. A benchmark of 27 methods across 29 datasets treated generalization across cellular contexts and generalization across perturbations as distinct scenarios. [Wei et al. (2026)](https://doi.org/10.1038/s41592-025-02980-0).

| Held-out unit | What the model may still know | Baseline with comparable information | Claim supported by this split |
| --- | --- | --- | --- |
| Cells within a condition | Other cells from the same sample and condition | Mean or empirical distribution of the remaining cells | Reproduction of a familiar population |
| Donor or independent culture | The same condition in other biological replicates | Average response over training replicates | Reproducibility across specimens |
| Single target | Other perturbations in the same context, plus any permitted target features | Control profile, training mean and feature-matched linear predictor | Recovery of a target-specific effect |
| Pair with both singles observed | The two single responses in the relevant context | Sum of the single effects on the evaluation scale | Additional information about an interaction |
| Pair with neither single observed | Other genes and any external functional annotations | Average training response and a predictor using the same annotations | Extrapolation to previously unmeasured targets |
| Cell type or cell line | Its untreated cells and possibly the same target in other cell types | Transfer of a measured effect from another context | Adaptation to the new context |
| Compound, dose or time | Other compounds, neighboring doses or earlier observations, as specified | Chemical similarity, interpolation or persistence of the last state | Chemical transfer, dose interpolation or temporal extrapolation, respectively |

**Information available before prediction.** Hold out complete units during model selection as well as testing. Fit learned preprocessing on the permitted training data and state whether test controls contribute to normalization or representation learning. Record which studies occur in the pretraining corpus, whether an external screen already measured the target, and which gene annotations each method receives. A zero-shot cell-line test can still include prior observations of every target in another line. [Kedzierska et al. (2025)](https://doi.org/10.1186/s13059-025-03574-x), [Wei et al. (2026)](https://doi.org/10.1038/s41592-025-02980-0), [Arc Institute, challenge design](https://arcinstitute.org/news/virtual-cell-challenge-2026-wrap-up).

## 7.2 Scoring a response

For a fixed context and sampling time, let $\mu_0$ be the vector of mean gene-expression values in matched controls, $\mu_p$ the mean under perturbation $p$, and $\widehat{\mu}_p$ its prediction. Define the observed and predicted responses on the same scale.

$$
\Delta_p = \mu_p-\mu_0, \qquad
\widehat{\Delta}_p = \widehat{\mu}_p-\mu_0.
$$

The scale matters. Averaging log-transformed expression across cells and taking the logarithm of an average count generally give different answers. A benchmark should specify the normalization, transformation, gene set and aggregation order before comparing methods. For a donor-level comparison, the paired contrasts also need to retain donor identity. [Squair et al. (2021)](https://doi.org/10.1038/s41467-021-25960-2), [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6), [Viñas Torné et al. (2026)](https://doi.org/10.1038/s41587-025-02777-8).

| Question | Possible readout | What can produce a misleading result? |
| --- | --- | --- |
| Are effect sizes accurate? | Mean absolute error, mean squared error or Euclidean distance across genes | A large number of nearly unchanged genes can favor a prediction close to the control. [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6). |
| Is the response pattern correct? | Pearson correlation of the observed and predicted change vectors, often called Pearson Δ | Multiplying every nonconstant effect by two preserves perfect correlation while doubling every magnitude. A constant change vector gives an undefined correlation. [Viñas Torné et al. (2026)](https://doi.org/10.1038/s41587-025-02777-8). |
| Can the model identify which perturbation occurred? | Rank the matching observed response among alternative perturbations, as in a perturbation discrimination score (PDS) | A shared stress program can yield high correlation against controls for every target. [Viñas Torné et al. (2026)](https://doi.org/10.1038/s41587-025-02777-8), [Adduri et al. (2026)](https://doi.org/10.1016/j.cell.2026.07.052). |
| Which genes respond? | Precision, recall, direction agreement and Jaccard overlap of differential-expression sets | Thresholds, cell numbers and replicate structure affect the list. Define the eligible genes and how empty sets are scored. [Squair et al. (2021)](https://doi.org/10.1038/s41467-021-25960-2), [Adduri et al. (2026)](https://doi.org/10.1016/j.cell.2026.07.052). |
| Is heterogeneity preserved? | Marker distributions, responder fractions, energy distance or maximum mean discrepancy | A prediction can match the mean while losing a rare state. Distances depend on feature choice and scaling. [Peidli et al. (2024)](https://doi.org/10.1038/s41592-023-02144-y), [Bunne et al. (2023)](https://doi.org/10.1038/s41592-023-01969-x). |
| Are the predicted fates correct? | Agreement with clonal outcomes and observed lineage relationships | Accurate terminal frequencies can coexist with incorrect ancestry. [Yeo et al. (2021)](https://doi.org/10.1038/s41467-021-23518-w), [Osakwe et al. (2026)](https://doi.org/10.1093/bioinformatics/btag414). |

**Quantifying uncertainty.** Variation among cells describes heterogeneity within a sample. Variation among independent donors or cultures describes biological reproducibility. Randomly dividing one sample estimates the agreement attainable at a particular cell count within that sample. A donor-level interval requires donor-level replication. For a model that returns predictive intervals, one can check how often the measured effect falls inside the stated interval across held-out conditions and whether coverage deteriorates for new contexts. [Squair et al. (2021)](https://doi.org/10.1038/s41467-021-25960-2), [Ashuach et al. (2023)](https://doi.org/10.1038/s41592-023-01909-9), [Cell-Eval reference comparisons](https://github.com/ArcInstitute/cell-eval).

## 7.3 When single effects are known

For a pair of perturbations A and B, the additive prediction on the chosen expression scale is the control profile plus both single effects. The interaction residual is the difference between the observed pair and that prediction. [Norman et al. (2019)](https://doi.org/10.1126/science.aax4438), [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6).

$$
\widehat{\mu}_{AB}^{\,\mathrm{add}}=\mu_A+\mu_B-\mu_0,\qquad
I_{AB}=\mu_{AB}-\widehat{\mu}_{AB}^{\,\mathrm{add}}.
$$

For example, take a gene with a control value of 4 and single-perturbation values of 6 and 5. The additive prediction is 7. If the observed pair gives 8, its residual is +1. A model predicting 7 recovers three of the four units of total change while predicting zero interaction. The biological meaning of a positive residual depends on the direction of the single effects, the expression scale and the variation across replicates.

In the Norman dataset, Ahlmann-Eltze and colleagues trained on all 100 single perturbations and 62 of 124 pairs. They evaluated the remaining 62 pairs and repeated the comparison over five partitions. On the 1,000 most highly expressed genes, the sum of the single effects yielded lower expression error than the deep models they tested. The study also examined whether the models identified departures from additivity. This second comparison addresses the residual in the equation above. [Norman et al. (2019)](https://doi.org/10.1126/science.aax4438), [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/double-perturbations.png" alt="Errors for held-out double perturbations and the recovery of nonadditive interactions across models." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 10.</strong> Prediction of a combined expression profile and detection of an interaction are separate tasks. Panel a compares errors against the additive baseline. Panel c evaluates interaction calls as the false discovery proportion changes. <a href="https://www.nature.com/articles/s41592-025-02772-6/figures/1">Ahlmann-Eltze et al. (2025), Fig. 1</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

The original GEARS paper also reported performance on the 20 most differentially expressed genes for each perturbation. Selecting responsive genes using measured test outcomes can be useful for a retrospective analysis of effect direction. Predicting which genes should enter that list is a separate task. The gene subset, the availability of single effects and the baseline all matter when comparing the conclusions of the two studies. [Roohani et al. (2024)](https://doi.org/10.1038/s41587-023-01905-6), [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6).

## 7.4 When targets are unseen

For a completely unobserved single perturbation, its measured effect is unavailable. Ahlmann-Eltze and colleagues compared predictions with the mean training profile and a regularized linear model that uses gene and perturbation representations. Across the single-perturbation datasets, the deep models did not consistently improve on these baselines. In that comparison, the linear model could use a target's expression pattern only if the target was among the measured genes. The authors therefore restricted scoring to targets with predictions from all the models being compared. [Ahlmann-Eltze et al. (2025)](https://doi.org/10.1038/s41592-025-02772-6).

<figure style="text-align: center; margin: 2rem 0;">
    <img src="../99_Assets/images/ai-virtual-cell/single-perturbations.png" alt="Errors of learned models and simple predictors for unseen single perturbations in three datasets." style="max-width: 100%; height: auto;" loading="lazy" />
    <figcaption style="font-size: 0.9rem; margin-top: 0.5rem;">
        <strong>Figure 11.</strong> For unseen single perturbations, the available baselines change. The red lines in panel a summarize prediction errors within each dataset. <a href="https://www.nature.com/articles/s41592-025-02772-6/figures/2">Ahlmann-Eltze et al. (2025), Fig. 2</a>. <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>.
    </figcaption>
</figure>

**Why a constant prediction can score well.** Suppose most perturbations share a strong response to stress. A predictor returning that response for every target can correlate well with each observed change relative to untreated controls. For a given observed response, all of its predictions tie. The Systema authors tested a baseline that averages the two measured single-perturbation profiles, substituting the mean of all perturbed training cells for each missing profile. On Norman pairs for which neither single response was available, this baseline returned the same profile for every pair. It still achieved an 11% relative improvement in Pearson Δ over GEARS. [Viñas Torné et al. (2026)](https://doi.org/10.1038/s41587-025-02777-8).

Systema examines the response relative to the centroid of perturbed profiles to reduce the contribution of changes common to many interventions. Subtracting a shared vector from measured and predicted profiles can change their correlation across genes. Their difference, and therefore their squared error, stays the same. A reference calculated from measured test outcomes can be used for retrospective scoring. Constructing a prospective prediction requires a reference available before those outcomes are measured. [Viñas Torné et al. (2026)](https://doi.org/10.1038/s41587-025-02777-8).

## 7.5 Virtual Cell Challenge

The Arc Institute changed both the question and the evaluation between the first two editions. The distinction is easiest to see by asking which measurements the organizers supplied for the target cell context.

| Feature | 2025 challenge | 2026 challenge |
| --- | --- | --- |
| Biological context | H1 human embryonic stem cells | Six cell lines, with three for validation and three for testing |
| Information supplied | Profiles for 150 training perturbations in H1 | Control profiles and target lists for each new line |
| Held-out outcomes | 50 validation and 100 test perturbations in H1 | Responses to a panel of 300 test targets in AC16, MOLM13 and U-87MG |
| Main comparison | New perturbations in a context with training responses | Transfer to contexts for which the challenge supplied controls only |
| Scoring | Differential expression score, perturbation discrimination and mean absolute error | Six measures covering perturbation identity, expression error, fold change, direction and gene-set overlap |
| Primary documentation | [Dataset and split](https://arcinstitute.org/news/behind-the-data-virtual-cell-challenge), [2025 results](https://arcinstitute.org/news/virtual-cell-challenge-2025-wrap-up) | [2026 design and results](https://arcinstitute.org/news/virtual-cell-challenge-2026-wrap-up), [scoring rules](https://github.com/ArcInstitute/cell-eval2/blob/main/docs/vcc2026_metrics/vcc2026-metrics.md) |

**A strong reference for transfer.** Public data from another cell line existed for 299 of the 300 test targets in 2026. An informative baseline therefore applies each target's previously measured effect to controls from the new line. The winning CellularAI method combined estimates from multiple screens, used the new line's control profile to adjust those estimates, and generated cells consistent with the predicted effects. Its training sources included the Illumina Billion Cell Atlas and public screens. Reproducing the published system requires access to the corresponding training summaries. [Arc Institute (2026)](https://arcinstitute.org/news/virtual-cell-challenge-2026-wrap-up), [CellularAI method](https://github.com/Illumina/CellularAI/blob/main/docs/method.md), [data access](https://github.com/Illumina/CellularAI).

**Interpreting the score.** The organizers scaled each metric within a line relative to a context-mean prediction (0) and the average agreement between random halves of measured cells (1). The overall score averaged six metrics over three lines. The winning score of 0.4399 is on that relative scale. The same entry scored 0.8313 on perturbation discrimination and 0.0642 on the normalized Jaccard measure. This entry recovered more of the gap between the two references for perturbation identity than for overlap of responsive genes. Changes in the task and scoring prevent a direct numerical comparison with the 2025 leaderboard. [Results table and normalization](https://arcinstitute.org/news/virtual-cell-challenge-2026-wrap-up), [metric definitions](https://github.com/ArcInstitute/cell-eval2/blob/main/docs/vcc2026_metrics/vcc2026-metrics-brief.md).

# 8. Biological applications and outlook

## 8.1 From an embedding to cardiac contractility

The Geneformer study asked which computational gene deletions shifted a cardiomyocyte representation toward a non-failing state. The authors then tested candidates in engineered cardiac microtissues derived from induced pluripotent stem cells (iPSCs) bearing a truncating *TTN* variant. Separate disruptions of *GSN* and *PLN* each improved contractile stress, the force generated per unit area, in that experimental model. This functional measurement tests whether the candidate affects a property of the tissue that was absent from the expression-based ranking. The result supports prioritization of these candidates in the tested genetic background. [Theodoris et al. (2023), Fig. 6](https://www.nature.com/articles/s41586-023-06139-9/figures/6).

## 8.2 From a developmental trajectory to a regulator

The moscot pancreas study integrated gene expression and chromatin accessibility from developing mouse pancreas and implicated *NEUROD2* in the epsilon-cell lineage. The authors tested the prediction in a human iPSC-derived islet model. Islets lacking *NEUROD2* had fewer ghrelin-expressing cells and lower *GHRL* RNA levels than wild-type controls. This comparison tests a predicted regulator of differentiation. The probability assigned to any particular ancestor–descendant relationship still requires evidence about ancestry. [Klein et al. (2025), Fig. 5](https://www.nature.com/articles/s41586-024-08453-2/figures/5).

## 8.3 Which additional observation would change the conclusion?

| Observed result | Competing explanations | Discriminating evidence |
| --- | --- | --- |
| Average expression increases after treatment | Individual cells induce a marker, or cells already expressing it become more abundant | Within-state expression, cell counts and survival measurements, as in Figure 1. [Zhang et al. (2026)](https://doi.org/10.1016/j.cell.2026.08.035). |
| A model predicts the correct proportion of a differentiated population | The right progenitors reach that state, or different lineage assignments produce the same endpoint | Fate measurements from independently tracked clones. [Weinreb et al. (2020)](https://doi.org/10.1126/science.aaw3381), [Yeo et al. (2021)](https://doi.org/10.1038/s41467-021-23518-w), [Osakwe et al. (2026)](https://doi.org/10.1093/bioinformatics/btag414). |
| A cell's expression predicts a tissue region | The signal comes from cell-type identity, local variation within a type, or both | Comparison against a cell-type-only predictor on independent sections. [Tejada-Lapuerta et al. (2025)](https://doi.org/10.1038/s41592-025-02814-z). |
| RNA returns to baseline after withdrawal | Functional recovery is complete, or proteins and cell behavior retain a memory of exposure | A later protein or functional readout paired with the RNA measurement. [Gayoso et al. (2021)](https://doi.org/10.1038/s41592-020-01050-x), [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042). |

## 8.4 Outlook

The studies above illustrate three complementary ways to make a cell model more informative. Paired assays constrain the mapping between molecular measurements. Perturbation experiments reveal which responses transfer across conditions. Time courses, tracked cells and lineage data constrain how one state gives rise to another. A model that combines these sources can be tested by withholding a complete biological context or intervention history and comparing several predicted outcomes from the same starting state. [Bunne et al. (2024)](https://doi.org/10.1016/j.cell.2024.11.015), [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042), [Osakwe et al. (2026)](https://doi.org/10.1093/bioinformatics/btag414).

The interferon example brings these requirements together. A model can first predict the expression distribution of stimulated CD4 T cells. Its next test is whether it recovers differences between donors. A model that claims to capture memory must also predict which cells keep responding after the stimulus is removed. Each successive claim changes the measurement required to verify it, from a held-out population to independent donors and finally to time-resolved observations. [Kang et al. (2018)](https://doi.org/10.1038/nbt.4042), [Lotfollahi et al. (2019)](https://doi.org/10.1038/s41592-019-0494-8), [Chen et al. (2022)](https://doi.org/10.1038/s41586-022-05046-9), [Xing and Song (2026)](https://doi.org/10.1016/j.cell.2026.08.042).

# 9. Data, models and evaluation resources

| Resource | Contents | How to interpret or reuse it |
| --- | --- | --- |
| Arc Virtual Cell Atlas | Observational and perturbational collections, including scBaseCount, Tahoe-100M and released 2025 challenge data | Record the component dataset and its release. The same observations may appear through more than one catalog. [Atlas](https://arcinstitute.org/tools/virtualcellatlas), [release and download information](https://github.com/ArcInstitute/arc-virtual-cell-atlas/). |
| scPerturb | Harmonized molecular perturbation studies and distributional comparisons | Retain original study, condition and assay identifiers when defining independent splits. [Study and data availability](https://www.nature.com/articles/s41592-023-02144-y#data-availability). |
| Tahoe-100M | Single-cell drug responses in 50 cancer cell lines | Specify whether a split holds out compounds, dose levels or cell lines. [Zhang et al. (2026)](https://doi.org/10.1016/j.cell.2026.08.035), [Dataset](https://huggingface.co/datasets/tahoebio/Tahoe-100M). |
| Illumina Billion Cell Atlas | Genetic perturbation data used in CellularAI | Dataset access and the precomputed training summaries have separate requirements. [Atlas](https://www.illumina.com/areas-of-interest/genomics-in-drug-development/cell-atlas.html), [CellularAI repository](https://github.com/Illumina/CellularAI). |
| Virtual Cells Platform | Models and datasets across transcriptomics, microscopy and other modalities | Individual records identify the prediction task and available artifacts. [Data](https://virtualcellmodels.cziscience.com/datasets), [models](https://virtualcellmodels.cziscience.com/models). |
| Google DeepMind CellGemma | A model producing ranked, signed gene tokens in response to interventions | A separate dataset-specific decoder maps ranked tokens to continuous expression and log fold changes. [Model documentation](https://docs.cloud.google.com/gemini/platform/models/open-models/cellgemma?hl=en). |
| Virtual Cell Challenge and Cell-Eval | Annual benchmark tasks and implementations of response metrics | Record the challenge year, scoring version and gene exclusions. [Challenge](https://virtualcellchallenge.org/), [Cell-Eval](https://github.com/ArcInstitute/cell-eval), [Cell-Eval 2](https://github.com/ArcInstitute/cell-eval2). |

# References

> 1. Karr JR, Sanghvi JC, Macklin DN, et al. [A whole-cell computational model predicts phenotype from genotype](https://doi.org/10.1016/j.cell.2012.05.044). *Cell* **150**, 389–401 (2012).
> 2. Dixit A, Parnas O, Li B, et al. [Perturb-Seq: Dissecting Molecular Circuits with Scalable Single-Cell RNA Profiling of Pooled Genetic Screens](https://doi.org/10.1016/j.cell.2016.11.038). *Cell* **167**, 1853–1866.e17 (2016).
> 3. Kang HM, Subramaniam M, Targ S, et al. [Multiplexed droplet single-cell RNA-sequencing using natural genetic variation](https://doi.org/10.1038/nbt.4042). *Nature Biotechnology* **36**, 89–94 (2018).
> 4. Lopez R, Regier J, Cole MB, et al. [Deep generative modeling for single-cell transcriptomics](https://doi.org/10.1038/s41592-018-0229-2). *Nature Methods* **15**, 1053–1058 (2018).
> 5. Schiebinger G, Shu J, Tabaka M, et al. [Optimal-Transport Analysis of Single-Cell Gene Expression Identifies Developmental Trajectories in Reprogramming](https://doi.org/10.1016/j.cell.2019.01.006). *Cell* **176**, 928–943.e22 (2019).
> 6. Lotfollahi M, Wolf FA, Theis FJ. [scGen predicts single-cell perturbation responses](https://doi.org/10.1038/s41592-019-0494-8). *Nature Methods* **16**, 715–721 (2019).
> 7. Norman TM, Horlbeck MA, Replogle JM, et al. [Exploring genetic interaction manifolds constructed from rich single-cell phenotypes](https://doi.org/10.1126/science.aax4438). *Science* **365**, 786–793 (2019).
> 8. Srivatsan SR, McFaline-Figueroa JL, Ramani V, et al. [Massively multiplex chemical transcriptomics at single-cell resolution](https://doi.org/10.1126/science.aax6234). *Science* **367**, 45–51 (2020).
> 9. Weinreb C, Rodriguez-Fraticelli A, Camargo FD, et al. [Lineage tracing on transcriptional landscapes links state to fate during differentiation](https://doi.org/10.1126/science.aaw3381). *Science* **367**, eaaw3381 (2020).
> 10. Macklin DN, Ahn-Horst TA, Choi H, et al. [Simultaneous cross-evaluation of heterogeneous E. coli datasets via mechanistic simulation](https://doi.org/10.1126/science.aav3751). *Science* **369**, eaav3751 (2020).
> 11. Gayoso A, Steier Z, Lopez R, et al. [Joint probabilistic modeling of single-cell multi-omic data with totalVI](https://doi.org/10.1038/s41592-020-01050-x). *Nature Methods* **18**, 272–282 (2021).
> 12. Yeo GHT, Saksena SD, Gifford DK. [Generative modeling of single-cell time series with PRESCIENT enables prediction of cell trajectories with interventions](https://doi.org/10.1038/s41467-021-23518-w). *Nature Communications* **12**, 3222 (2021).
> 13. Squair JW, Gautier M, Kathe C, et al. [Confronting false discoveries in single-cell differential expression](https://doi.org/10.1038/s41467-021-25960-2). *Nature Communications* **12**, 5692 (2021).
> 14. Replogle JM, Saunders RA, Pogson AN, et al. [Mapping information-rich genotype-phenotype landscapes with genome-scale Perturb-seq](https://doi.org/10.1016/j.cell.2022.05.013). *Cell* **185**, 2559–2575.e28 (2022).
> 15. Chen W, Guillaume-Gentil O, Rainer PY, et al. [Live-seq enables temporal transcriptomic recording of single cells](https://doi.org/10.1038/s41586-022-05046-9). *Nature* **608**, 733–740 (2022).
> 16. Lotfollahi M, Klimovskaia Susmelj A, De Donno C, et al. [Predicting cellular responses to complex perturbations in high-throughput screens](https://doi.org/10.15252/msb.202211517). *Molecular Systems Biology* **19**, e11517 (2023).
> 17. Theodoris CV, Xiao L, Chopra A, et al. [Transfer learning enables predictions in network biology](https://doi.org/10.1038/s41586-023-06139-9). *Nature* **618**, 616–624 (2023).
> 18. Ashuach T, Gabitto MI, Koodli RV, et al. [MultiVI: deep generative model for the integration of multimodal data](https://doi.org/10.1038/s41592-023-01909-9). *Nature Methods* **20**, 1222–1231 (2023).
> 19. Bunne C, Stark SG, Gut G, et al. [Learning single-cell perturbation responses using neural optimal transport](https://doi.org/10.1038/s41592-023-01969-x). *Nature Methods* **20**, 1759–1768 (2023).
> 20. Roohani Y, Huang K, Leskovec J. [Predicting transcriptional outcomes of novel multigene perturbations with GEARS](https://doi.org/10.1038/s41587-023-01905-6). *Nature Biotechnology* **42**, 927–935 (2024).
> 21. Peidli S, Green TD, Shen C, et al. [scPerturb: harmonized single-cell perturbation data](https://doi.org/10.1038/s41592-023-02144-y). *Nature Methods* **21**, 531–540 (2024).
> 22. Cui H, Wang C, Maan H, et al. [scGPT: toward building a foundation model for single-cell multi-omics using generative AI](https://doi.org/10.1038/s41592-024-02201-0). *Nature Methods* **21**, 1470–1480 (2024).
> 23. Hao M, Gong J, Zeng X, et al. [Large-scale foundation model on single-cell transcriptomics](https://doi.org/10.1038/s41592-024-02305-7). *Nature Methods* **21**, 1481–1491 (2024).
> 24. Weiler P, Lange M, Klein M, et al. [CellRank 2: unified fate mapping in multiview single-cell data](https://doi.org/10.1038/s41592-024-02303-9). *Nature Methods* **21**, 1196–1205 (2024).
> 25. Zhang J, Larschan E, Bigness J, et al. [scNODE: generative model for temporal single cell transcriptomic data prediction](https://doi.org/10.1093/bioinformatics/btae393). *Bioinformatics* **40**, ii146–ii154 (2024).
> 26. Bunne C, Roohani Y, Rosen Y, et al. [How to build the virtual cell with artificial intelligence: Priorities and opportunities](https://doi.org/10.1016/j.cell.2024.11.015). *Cell* **187**, 7045–7063 (2024).
> 27. Klein D, Palla G, Lange M, et al. [Mapping cells through time and space with moscot](https://doi.org/10.1038/s41586-024-08453-2). *Nature* **638**, 1065–1075 (2025).
> 28. Kedzierska KZ, Crawford L, Amini AP, et al. [Zero-shot evaluation reveals limitations of single-cell foundation models](https://doi.org/10.1186/s13059-025-03574-x). *Genome Biology* **26**, 101 (2025).
> 29. Zeng Y, Xie J, Shangguan N, et al. [CellFM: a large-scale foundation model pre-trained on transcriptomics of 100 million human cells](https://doi.org/10.1038/s41467-025-59926-5). *Nature Communications* **16**, 4679 (2025).
> 30. Ahlmann-Eltze C, Huber W, Anders S. [Deep-learning-based gene perturbation effect prediction does not yet outperform simple linear baselines](https://doi.org/10.1038/s41592-025-02772-6). *Nature Methods* **22**, 1657–1661 (2025).
> 31. Wang X, Fan Y, Guo Y, et al. [Prediction of cellular morphology changes under perturbations with a transcriptome-guided diffusion model](https://doi.org/10.1038/s41467-025-63478-z). *Nature Communications* **16**, 8210 (2025).
> 32. Tejada-Lapuerta A, Schaar AC, Gutgesell R, et al. [Nicheformer: a foundation model for single-cell and spatial omics](https://doi.org/10.1038/s41592-025-02814-z). *Nature Methods* **22**, 2525–2538 (2025).
> 33. Viñas Torné R, Wiatrak M, Piran Z, et al. [Systema: a framework for evaluating genetic perturbation response prediction beyond systematic variation](https://doi.org/10.1038/s41587-025-02777-8). *Nature Biotechnology* **44**, 1050–1059 (2026).
> 34. Wei Z, Wang Y, Gao Y, et al. [Benchmarking algorithms for generalizable single-cell perturbation response prediction](https://doi.org/10.1038/s41592-025-02980-0). *Nature Methods* **23**, 451–464 (2026).
> 35. Somer J, Mannor S, Alon U. [Temporal tissue dynamics from a spatial snapshot](https://doi.org/10.1038/s41586-025-09876-1). *Nature* **650**, 490–499 (2026).
> 36. Bai D, Mo S, Zhang R, et al. [scLong: a billion-parameter foundation model for capturing long-range gene context in single-cell transcriptomics](https://doi.org/10.1038/s41467-026-69102-y). *Nature Communications* **17**, 2380 (2026).
> 37. Thornburg ZR, Maytin A, Kwon J, et al. [Bringing the genetically minimal cell to life on a computer in 4D](https://doi.org/10.1016/j.cell.2026.02.009). *Cell* **189**, 2582–2597.e27 (2026).
> 38. Copperman J, Mclean IC, Gross SM, et al. [Single-cell morphodynamical trajectories enable prediction of gene expression accompanying cell state change](https://doi.org/10.1016/j.cels.2026.101567). *Cell Systems* **17**, 101567 (2026).
> 39. Abir AR, Dip SA, Zhang L. [CFM-GP: unified conditional flow matching to learn gene perturbation across cell types](https://doi.org/10.1093/nargab/lqag087). *NAR Genomics and Bioinformatics* **8**, lqag087 (2026).
> 40. Osakwe A, Huang EH, Li Y. [scTimeBench: a streamlined benchmarking platform for single-cell time-series analysis](https://doi.org/10.1093/bioinformatics/btag414). *Bioinformatics* **42**, btag414 (2026).
> 41. Adduri AK, Gautam D, Bevilacqua B, et al. [Predicting cellular responses to perturbation across diverse contexts with State](https://doi.org/10.1016/j.cell.2026.07.052). *Cell* **189**, 5914–5931.e20 (2026).
> 42. Zhang J, Ubas AA, Svensson V, et al. [Tahoe-100M: Mapping drug-induced molecular phenotypes at single-cell resolution](https://doi.org/10.1016/j.cell.2026.08.035). *Cell* **189**, 5945–5961.e8 (2026).
> 43. Xing EP, Song L. [A world model of the virtual cell](https://doi.org/10.1016/j.cell.2026.08.042). *Cell* **189**, 5831–5844 (2026).
