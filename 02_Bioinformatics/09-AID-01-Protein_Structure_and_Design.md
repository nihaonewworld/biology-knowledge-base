---
Title: AI-driven Protein Design
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2025-05-10
Modified: 2026-01-19
---
# 1. Introduction

## 1.1 Protein Structure Prediction

> Structure Prediction addresses the fundamental biological challenge of mapping a linear amino acid sequence to its native three-dimensional conformation (Sequence $\rightarrow$ Structure). Grounded historically in Anfinsen's dogma, which posits that a protein's tertiary structure is uniquely determined by its primary sequence, the field has been revolutionized by deep learning architectures such as AlphaFold and ESMFold. By integrating evolutionary information from multiple sequence alignments (MSAs) with spatial attention mechanisms, modern algorithms can rapidly predict atomic coordinates with near-experimental accuracy. This capability is pivotal for elucidating molecular mechanisms, characterizing target-ligand interactions, and providing the structural foundations necessary for modern rational drug design.

## 1.2 Protein Engineering

> Protein engineering

## 1.3 Protein design

> **AI-driven Protein Design** represents a transformative paradigm in structural biology and macromolecular engineering, transitioning the field from the empirical modification of natural proteins to the **de novo generation of entirely novel molecular structures**. This technology fundamentally operates across two interconnected computational vectors: backbone generation, which utilizes **geometric diffusion models** (e.g., RFdiffusion) to sculpt stable, target-specific 3D scaffolds, and sequence design (inverse folding), which leverages **deep graph neural networks** (e.g., ProteinMPNN) to identify optimal amino acid sequences that precisely fold into those scaffolds. Enriched by large protein language models (pLMs) that decode evolutionary syntax and verified in silico through high-fidelity structural predictors, this programmable approach bypasses the screening constraints of traditional directed evolution.
> Inverse Folding, often referred to as fixed-backbone protein design, solves the mathematical reverse of the structure prediction problem by mapping a target three-dimensional backbone topology to viable amino acid sequences (Structure $\rightarrow$ Sequence). Given a specific geometric scaffold, inverse folding algorithms navigate a vast combinatorial sequence space to identify primary structures optimized to stabilize the desired fold while minimizing energetic frustration. Contemporary methodologies rely heavily on geometric graph neural networks (GNNs), such as ProteinMPNN, which treat the protein backbone as a spatial graph and utilize message-passing operations to condition sequence selection on local structural environments. This technology serves as a cornerstone for de novo protein engineering, enabling the customized creation of therapeutics, biosensors, and biocatalysts with unprecedented structural fidelity.

## 1.4 Application

> 1. Drug Discovery:
> 2. Vaccine Development: Rapid antigen design
> 3. Enzyme Engineering: Custom catalysts for industrial processes
> 4. Gene Therapy: Optimized delivery vectors

---
# 2. Protein Structure Prediction

## 2.1 Transformer Architecture

### a). [AlphaFold3](https://github.com/google-deepmind/alphafold3) & [AlphaFold2](https://github.com/google-deepmind/alphafold)

<figure style="text-align: center; margin: 2rem 0;">
    <img 
        src="https://media.springernature.com/full/springer-static/image/art%3A10.1038%2Fs41586-021-03819-2/MediaObjects/41586_2021_3819_Fig1_HTML.png" 
        alt="AlphaFold neural network model architecture and data processing pipeline"
        style="max-width: 100%; height: auto; border-radius: 4px;"
        loading="lazy"
    >
    <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
        <strong>Figure.</strong> AlphaFold Model Architecture. 
        Adapted from <a href="https://doi.org/10.1038/s41586-021-03819-2" target="_blank" rel="noopener noreferrer">Jumper et al. (2021)</a>, <i>Nature</i>.
    </figcaption>
</figure>

<figure style="text-align: center; margin: 2rem 0;">
    <img 
        src="https://media.springernature.com/full/springer-static/image/art%3A10.1038%2Fs41586-024-07487-w/MediaObjects/41586_2024_7487_Fig1_HTML.png" 
        alt="AlphaFold 3 neural network model architecture and biomolecular interaction prediction pipeline"
        style="max-width: 100%; height: auto; border-radius: 4px;"
        loading="lazy"
    >
    <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
        <strong>Figure.</strong> AlphaFold 3 Model Architecture. 
        Adapted from <a href="https://doi.org/10.1038/s41586-024-07487-w" target="_blank" rel="noopener noreferrer">Abramson et al. (2024)</a>, <i>Nature</i>.
    </figcaption>
</figure>

> [`AlphaFold Server`](https://alphafoldserver.com/)
> `AlphaFold-Multimer`
> [`ColabFold`](https://github.com/sokrypton/colabfold) offers accelerated prediction of protein structures and complexes by combining the fast homology search of MMseqs2 with AlphaFold2 or RoseTTAFold.
> 
> - Jumper, J., Evans, R., Pritzel, A. *et al.* Highly accurate protein structure prediction with AlphaFold. *Nature* **596**, 583–589 (2021). https://doi.org/10.1038/s41586-021-03819-2
> - Richard E., Michael O., *et al.* Protein complex prediction with AlphaFold-Multimer. bioRxiv 2021.10.04.463034; doi: https://doi.org/10.1101/2021.10.04.463034
> - Mirdita, M., Schütze, K., Moriwaki, Y. _et al._ ColabFold: making protein folding accessible to all. _Nat Methods_ **19**, 679–682 (2022). https://doi.org/10.1038/s41592-022-01488-1
> - Abramson, J., Adler, J., Dunger, J. *et al.* Accurate structure prediction of biomolecular interactions with AlphaFold 3. *Nature* **630**, 493–500 (2024). https://doi.org/10.1038/s41586-024-07487-w
> - [The Illustrated AlphaFold](https://elanapearl.github.io/blog/2024/the-illustrated-alphafold/)

### b). [RoseTTAFold](https://github.com/RosettaCommons/RoseTTAFold) & [RoseTTAFold All-Atom](https://github.com/baker-laboratory/RoseTTAFold-All-Atom)

> RoseTTAFold: Accurate prediction of protein structures and interactions using a 3-track network.
> RoseTTAFold All-Atom
> 
> - Minkyung Baek et al., Accurate prediction of protein structures and interactions using a three-track neural network. Science 373, 871-876 (2021). DOI:10.1126/science.abj8754
> - Rohith Krishna et al., Generalized biomolecular modeling and design with RoseTTAFold All-Atom. Science 384, eadl2528 (2024). DOI:10.1126/science.adl2528

### c). [ESMFold2](https://github.com/Biohub/esm) & [ESMFold](https://github.com/facebookresearch/ESM):

> - Zeming Lin et al., Evolutionary-scale prediction of atomic-level protein structure with a language model. Science 379, 1123-1130 (2023). DOI:10.1126/science.ade2574
> - Salvatore Candido et al., Language Modeling Materializes a World Model of Protein Biology. bioRxiv 2026.06.03.729735; doi: https://doi.org/10.64898/2026.06.03.729735

### d). [Boltz-2](https://github.com/jwohlwend/boltz)

> `Boltz` is a family of models for biomolecular interaction prediction.
> 
> - Jeremy Wohlwend et al., Boltz-1 Democratizing Biomolecular Interaction Modeling. bioRxiv 2024.11.19.624167; doi: https://doi.org/10.1101/2024.11.19.624167
> - Saro Passaro et al., Boltz-2: Towards Accurate and Efficient Binding Affinity Prediction. bioRxiv 2025.06.14.659707; doi: https://doi.org/10.1101/2025.06.14.659707
> - 

### e). [Chai-1](https://github.com/chaidiscovery/chai-lab)

> Chai-1 is a multi-modal foundation model for molecular structure prediction that performs at the state-of-the-art across a variety of benchmarks. Chai-1 enables unified prediction of proteins, small molecules, DNA, RNA, glycosylations, and more.
> 
> - Chai Discovery team, Jacques B., *et al.* Chai-1: Decoding the molecular interactions of life. bioRxiv 2024.10.10.615955; doi: https://doi.org/10.1101/2024.10.10.615955

### f). [Protenix](https://github.com/bytedance/Protenix)

> Protenix is built for high-accuracy structure prediction.
> 
> - ByteDance AML AI4Science Team, *et al.* Protenix - Advancing Structure Prediction Through a Comprehensive AlphaFold3 Reproduction. bioRxiv 2025.01.08.631967; doi: https://doi.org/10.1101/2025.01.08.631967

### Other

> 1. [ProstT5](https://github.com/mheinzinger/ProstT5):
> - A. Elnaggar et al., ProtTrans: Toward Understanding the Language of Life Through Self-Supervised Learning. in IEEE Transactions on Pattern Analysis and Machine Intelligence, vol. 44, no. 10, pp. 7112-7127, 1 Oct. 2022, doi: 10.1109/TPAMI.2021.3095381

## 2.2 Homology Modeling

### [MODELLER](https://salilab.org/modeller/)

> `Modeller` is a program for homology or comparative modeling of protein three-dimensional structures

```shell
# Prepare Input Files (RFdiffusion)
python ./utils/prepare_inputs.py --scaffold-pdb={input.pdb} --sequence-file={input.fa}
# Create MODELLER Script
python ./utils/build_model.py
# Analyse Generated Models
python ./utils/analyse_models.py
# Validate the Best Model
python ./utils/validate_best_model.py
# Visualise the Final Model
PyMOL ...
# Export Final Results
python ./utils/export_results.py
```

# 3. Protein Design

> From Structure Generation to Full Atomic Models

## 3.1 Backbone Generation

> Use diffusion models such as RFdiffusion to "hallucinate" new structures by denoising random atomic configurations until a viable structure emerges.

### a). RFdiffusion

> [RFdiffusion](https://github.com/RosettaCommons/RFdiffusion) (RoseTTAFold Diffusion) is an open-source method for structure generation, with or without conditional information (a motif, target, etc.). It is a generative model for protein structure design based on denoising diffusion probabilistic models.
> - Watson, J.L., Juergens, D., Bennett, N.R. et al. De novo design of protein structure and function with RFdiffusion. Nature 620, 1089–1100 (2023). https://doi.org/10.1038/s41586-023-06415-8

<figure style="text-align: center; margin: 2rem 0;">
    <img 
        src="https://media.springernature.com/full/springer-static/image/art%3A10.1038%2Fs41586-023-06415-8/MediaObjects/41586_2023_6415_Fig1_HTML.png" 
        alt="Diffusion models for protein structure design architecture and workflow"
        style="max-width: 100%; height: auto; border-radius: 4px;"
        loading="lazy"
    >
    <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
        <strong>Figure.</strong> Diffusion models for protein structure design. 
        Adapted from <a href="https://doi.org/10.1038/s41586-023-06415-8" target="_blank" rel="noopener noreferrer">Watson et al. (2023)</a>, <i>Nature</i>.
    </figcaption>
</figure>

```shell
# De novo design
python ./scripts/run_inference.py \
	'contigmap.contigs=[150-150]' \
	inference.output_prefix={output.prefix} \
	inference.num_designs=10

# Motif scaffolding
python ./scripts/run_inference.py \
	'contigmap.contigs=[5-15/A10-25/30-40/0 B1-100]' \
	inference.input_pdb={input.motif.pdb} \
	inference.output_prefix={output.prefix} \
	inference.num_designs=100 \
	denoiser.noise_scale_ca=1 \
    denoiser.noise_scale_frame=1

# Partial diffusion

# Binder Design
python scripts/run_inference.py \
    'contigmap.contigs=[A1-150/0 75-85]' \
    'ppi.hotspot_res=[A30,A33,A45]' \
    inference.input_pdb={input.motif.pdb} \
    inference.output_prefix={output.prefix} \
    inference.num_designs=100 \
    denoiser.noise_scale_ca=1 \
    denoiser.noise_scale_frame=1
```

```shell
# Docker
docker pull rosettacommons/rfdiffusion:latest

docker run -it --rm --gpus all \
	-v $HOME/models:$HOME/models \
	-v $HOME/inputs:$HOME/inputs \
	-v $HOME/outputs:$HOME/outputs \
	rfdiffusion \
	inference.output_prefix=$HOME/outputs/motifscaffolding \
	inference.model_directory_path=$HOME/models \
	inference.input_pdb=$HOME/inputs/5TPN.pdb \
	inference.num_designs=10 \
	'contigmap.contigs=[10-40/A163-181/10-40]'
```

```shell
# Analyse Generated Structures
python ./utils/analyse_structures.py --prefix={input.prefix}
# Select Best Design
python ./utils/select_best_design.py --prefix={input.prefix}
# Prepare Structure for ProteinMPNN
python ./utils/prepare_scaffold.py --input_pdb={input.pdb} --output_pdb={output.pdb}
```

### b). [Rosetta](https://github.com/RosettaCommons/rosetta)

> The Rosetta software suite includes algorithms for computational modeling and analysis of protein structures. It has enabled notable scientific advances in computational biology, including de novo protein design, enzyme design, ligand docking, and structure prediction of biological macromolecules and macromolecular complexes.

### c). [Chroma](https://github.com/generatebio/chroma)

> Chroma is a generative model for designing proteins programmatically.

## 3.2 Sequence Design

> Utilize tools like ProteinMPNN to find the specific amino acid sequence that will fold into the generated backbone structure.

### a). [ProteinMPNN](https://github.com/dauparas/ProteinMPNN)

> ProteinMPNN is a message-passing neural network that designs amino acid sequences for given protein backbone structures.
> - J. Dauparas *et al.*, Robust deep learning–based protein sequence design using ProteinMPNN.*Science***378**,49-56(2022).DOI:[10.1126/science.add2187](https://doi.org/10.1126/science.add2187).

<figure style="text-align: center; margin: 2rem 0;">
    <img 
        src="https://www.science.org/cms/10.1126/science.add2187/asset/45ce0aa1-07b3-4ad3-98d5-b52186a131a9/assets/images/large/science.add2187-f1.jpg" 
        alt="ProteinMPNN neural network architecture and workflow for robust protein sequence design"
        style="max-width: 100%; height: auto; border-radius: 4px;"
        loading="lazy"
    >
    <figcaption style="font-size: 0.9rem; color: #555; margin-top: 0.5rem;">
        <strong>Figure.</strong> ProteinMPNN architecture. 
        Adapted from <a href="https://doi.org/10.1126/science.add2187" target="_blank" rel="noopener noreferrer">Dauparas et al. (2022)</a>, <i>Science</i>.
    </figcaption>
</figure>


```shell
python protein_mpnn_run.py --pdb_path {input.pdb} \
	--model_name "v_48_020" --sampling_temp "0.1" \
	--num_seq_per_target 50 --out_folder {output.dir}
# --sampling_temp: Controls sequence diversity, (0.05 ~ 0.1, 0.2 ~ 0.3)
# --num_seq_per_target: Number of sequences to generate, (50 ~ 200)
# --model_name: Different models available
```

```shell
# Analyse Sequence Properties
python analyse_sequences.py --fasta_file={input.fa}
# Filter and Select Sequences
python select_sequences.py --input_file={input.fa}
# Validate Sequence-Structure Compatibility (need dssp)
python validate_design.py --sequences-file={input.fa} --structure-file={input.pdb}
# Select Best Sequence
python extract_best_sequence.py --input_fasta={input.fa} --output_fasta={output.fa}
```

## 3.3 Structure Validation

> 

## 3.4 Experimental Validation

> The designed sequences are synthesized in a lab to verify their function and structure.
> 1. Gene synthesis and vector construction
> 2. Protein expression
> 3. Protein purification
> 4. Characterization

---
# Infrastructure & Toolkit

## a). [Foundry](https://github.com/RosettaCommons/foundry)

> Foundry provides tooling and infrastructure for using and training all classes of models for protein design, including design (RFD3), inverse folding (ProteinMPNN) and protein folding (RF3).

---
# Database

> 1. [UniProt](https://www.uniprot.org/): The Universal Protein Resource (UniProt) is a comprehensive, high-quality, and freely accessible repository that integrates **protein sequence data with detailed functional annotations**.
> 2. [PDB](https://www.rcsb.org/): The RCSB Protein Data Bank (RCSB PDB) serves as a global archive for **the three-dimensional (3D) structural data of macromolecular complexes**, including proteins, DNA, and RNA.
> 3. [DSSP](https://github.com/PDB-REDO/dssp): DSSP (Dictionary of Secondary Structure in Proteins) is an algorithm originally designed by Wolfgang Kabsch and Chris Sander to standardise secondary structure assigment based on atomic coordinates.

---
# Platform

> 1. [Cradle](https://www.cradle.bio/)

---
# Reference

> 1. [DL4Proteins](https://github.com/Graylab/DL4Proteins-notebooks) Jupyter Notebooks Teach how to use Artificial Intelligence for Biomolecular Structure Prediction and Design.
> 2. [EvoSite3D](https://github.com/romainstuder/evosite3d): A comprehensive repository of scripts, software, and tutorials for molecular evolution, computational protein design, and structural bioinformatics.
> 3. [A roadmap for AI-driven protein design](https://github.com/miangoar/AI-driven-protein-design)
> 4. Zeming Lin et al. ,Evolutionary-scale prediction of atomic-level protein structure with a language model.Science379,1123-1130(2023).DOI:10.1126/science.ade2574.
> 5. Koh, H.Y., Zheng, Y., Yang, M. *et al.* AI-driven protein design. *Nat Rev Bioeng* **3**, 1034–1056 (2025). https://doi.org/10.1038/s44222-025-00349-8.