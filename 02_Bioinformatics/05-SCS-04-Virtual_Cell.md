---
Title: Artificial Intelligence Virtual Cell
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2026-05-17
Modified: 2026-10-31
---
# 1. Introduction

> **AI virtual cell (AIVC)** is a multi-scale, multi-modal large neural network-based model that can represent and simulate the behavior of molecules, cells, and tissues across diverse states.
> Challenges include: (1) **Multi-scale modeling**: cells operate across multiple scales in time and space, from atomic to molecular to cellular to histological, with functional properties emerging through nonlinear transformations from one scale to another. (2) **Diverse processes with a massive number of interacting components**: cellular function encompasses numerous interacting processes, such as gene regulation, metabolic pathways, and signal transduction. Each process involves a multitude of biomolecular species in diverse, dynamic configurations and states. (3) **Nonlinear dynamics**: most cellular processes are highly nonlinear, so small changes in inputs can lead to complex changes in outputs.

# 2. Main Modeling Approaches

## 2.1 Representation Models

> 1. [scVI](https://github.com/scverse/scvi-tools): [scvi-tools](https://scvi-tools.org/) (single-cell variational inference tools) is a package for probabilistic modeling and analysis of single-cell omics data.
## 2.2 Foundation Models

> 1. [Geneformer](https://huggingface.co/ctheodoris/Geneformer) is a foundational transformer model pretrained on a large-scale corpus of human single cell transcriptomes to enable context-aware predictions in settings with limited data in network biology.
> 2. [scGPT](https://github.com/bowang-lab/scgpt): Towards Building a Foundation Model for Single-Cell Multi-omics Using Generative AI.
> 3. [scFoundation](https://github.com/biomap-research/scFoundation) is a foundation model for single-cell and spatial omics.
> 4. [Nicheformer](https://github.com/theislab/nicheformer) is a transformer-based foundation model pre-trained on over 110 million human and mouse cells from dissociated and spatial transcriptomics datasets across 73 tissues. It learns spatially informed cell representations to predict cellular niches, tissue regions, and local cell-type composition, enabling the inference and transfer of spatial context to conventional scRNA-seq data.
> 5. [CellFM](https://github.com/biomed-AI/CellFM) is a large-scale foundation model pre-trained on transcriptomic profiles from over 100 million human cells. It enables a range of downstream applications, including cell-type annotation, cellular perturbation response prediction, gene function inference, and the characterization of gene–gene relationships.
> 6. [scLong](https://github.com/BaiDing1234/scLong) is a billion-parameter foundation model pre-trained on transcriptomic data from 48 million cells. It employs self-attention across approximately 28,000 genes in the human genome to capture long-range gene dependencies and contextual relationships. Its applications include predicting transcriptional responses to genetic and chemical perturbations, forecasting cancer drug responses, and inferring gene regulatory networks.
> 7. [JCVI-syn3A](https://github.com/Luthey-Schulten-Lab/Minimal_Cell_4DWCM) is an integrated whole-cell model that simulates the spatial organization and kinetics of molecular processes throughout the approximately 100-minute cell cycle of a genetically minimal bacterium. It enables the simulation of cellular physiology, growth, and interactions among molecular processes to investigate whole-cell behavior.

## 2.3 Perturbation-response Models

> 1. [scGen](https://github.com/theislab/scgen) is a generative model to predict single-cell perturbation response across cell types, studies and species.
> 2. [CPA](https://github.com/theislab/CPA) (Compositional Perturbation Autoencoder) is a framework to learn the effects of perturbations at the single-cell level. CPA encodes and learns phenotypic drug responses across different cell types, doses, and combinations.
> 3. [CellOT](https://github.com/bunnech/cellot) is a framework for learning the response of individual cells to a given perturbation by coupling these unpaired distributions.
> 4. [GEARS](https://github.com/snap-stanford/GEARS) is a method that can predict transcriptional response to both single and multi-gene perturbations using single-cell RNA-sequencing data from perturbational screens.
> 5. [**State**](https://github.com/ArcInstitute/state) is a machine-learning framework designed to predict cellular responses to perturbations while accounting for cellular heterogeneity within and across experiments. Trained on single-cell gene expression profiles, it models perturbation-induced transcriptional changes across cell populations, enabling the prediction of cellular responses under diverse experimental conditions.

## 2.4 Virtual Cell World Model




# 3. Evaluation & Benchmark


[CellularAI](https://github.com/Illumina/CellularAI) is an algorithm designed to predict transcriptome-wide responses to genetic perturbations in unseen cell types.

---
# Database

> 1. [Arc Virtual Cell Atlas](https://github.com/ArcInstitute/arc-virtual-cell-atlas/) is a collection of high quality, curated, open datasets assembled for the purpose of accelerating the creation of virtual cell models.
> 2. [Virtual Cells Platform](https://virtualcellmodels.cziscience.com/) is an integrated resource for AI-driven biological research, providing access to machine learning models, biological datasets, benchmarking tools, and computational workflows.
> 3. [Tahoe-100M](https://huggingface.co/datasets/tahoebio/Tahoe-100M) is a giga-scale single-cell perturbation atlas comprising 100 million transcriptomes from 50 diverse cancer cell lines treated with 1,100 drug-dose conditions.
> 4. [Virtual Cell Challenge](https://virtualcellchallenge.org/)
> 5. [Google Deepmind](https://deepmind.google/)
> 6. [Illumina Billion Cell Atlas]() 

---
# References

> 1. Bunne C, Roohani Y, Rosen Y, et al. How to build the virtual cell with artificial intelligence: Priorities and opportunities. Cell, 187, 7045-7063. https://doi.org/10.1016/j.cell.2024.11.015.
> 2. Ahlmann-Eltze, C., Huber, W. & Anders, S. Deep-learning-based gene perturbation effect prediction does not yet outperform simple linear baselines. _Nat Methods_ **22**, 1657–1661 (2025). https://doi.org/10.1038/s41592-025-02772-6.
> 3. Xing E, Song L. A world model of the virtual cell. Cell, 189, 5831-5844. https://doi.org/10.1016/j.cell.2026.08.042.