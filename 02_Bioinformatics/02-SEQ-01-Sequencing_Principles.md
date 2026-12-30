---
Title: Principles and Development of Nucleic Acid Sequencing Technologies
Author: Cao Qiang
Email: qiangcao2014@gmail.com
Created: 2020-05-17
Modified: 2026-12-13
ai-usage: Original draft by author; text revised and expanded with the assistance of AI.
---
# Principles and Development of Nucleic Acid Sequencing Technologies

Different instruments infer a sequence from different observations. A Sanger chromatogram orders terminated fragments by length and identifies their terminal bases by dye color. Illumina sequencing by synthesis (SBS) records an optical signal from a cluster after each incorporation cycle. Direct nanopore sequencing records changes in ionic current as a strand moves through a pore. These differences help explain why each method produces characteristic errors and what counts as an independent observation. [[7]](#ref-7), [[9]](#ref-9), [[15]](#ref-15), [[28]](#ref-28)

The methods are grouped by how the signal is obtained.

- [First-generation sequencing](#first-generation-sequencing) reads a ladder of fragments separated by length.
- [Clonally amplified templates](#massively-parallel-sequencing-of-clonally-amplified-templates) produce a signal from many copies at one site.
- [Single-molecule sequencing](#single-molecule-sequencing) follows individual molecules during synthesis or passage through a pore.

For read quality and coverage, see [Interpreting Sequencing Reads](#interpreting-sequencing-reads). For a side-by-side comparison, see [Advantages and Limitations](#advantages-and-limitations-of-sequencing-technologies).

## Timeline of Sequencing Technology Development

Dates refer to the events described. A paper can appear online before its journal issue, and an instrument announcement can precede customer shipments.

| Date | Milestone |
| --- | --- |
| 1953-04 | Watson and Crick proposed the DNA double helix, supported by X-ray diffraction studies by Franklin and Gosling and by Wilkins and colleagues. [[1]](#ref-1), [[2]](#ref-2), [[3]](#ref-3) |
| 1965-03 | Holley and colleagues reported the complete sequence of yeast alanine transfer RNA. [[4]](#ref-4) |
| 1975-05 | Sanger and Coulson introduced the plus-and-minus sequencing method. [[5]](#ref-5) |
| 1977-02 | Maxam and Gilbert introduced base-selective chemical cleavage sequencing. [[6]](#ref-6) |
| 1977-12 | Sanger, Nicklen, and Coulson introduced dideoxy chain-termination sequencing. [[7]](#ref-7) |
| 1986-06 | Smith and colleagues demonstrated fluorescence detection for automated DNA sequencing. [[8]](#ref-8) |
| 1987-10 | Prober and colleagues introduced fluorescent chain-terminating ddNTPs for single-reaction sequencing. [[9]](#ref-9) |
| 1990-03 | Swerdlow and Gesteland demonstrated capillary gel electrophoresis for rapid, high-resolution separation of sequencing fragments. [[10]](#ref-10) |
| 1996-11 | Ronaghi and colleagues demonstrated real-time sequencing by detecting pyrophosphate release. [[11]](#ref-11) |
| 2001-02 | The International Human Genome Sequencing Consortium and Celera published separate analyses of the draft human genome. [NHGRI publication history](https://www.genome.gov/human-genome-project/20th-anniversary-of-landmark-human-genome-project-publications) |
| 2004-10 | The International Human Genome Sequencing Consortium reported the finished euchromatic human genome sequence. [[12]](#ref-12) |
| 2005-07 | Margulies and colleagues reported massively parallel bead-based pyrosequencing in picolitre reactors, establishing the 454 platform. [[13]](#ref-13) |
| 2005-12 | Solexa announced its cluster-based Genome Analysis System. The commercial Genome Analyzer launched in 2006. [Solexa announcement](https://www.sec.gov/Archives/edgar/data/913275/000089161806000134/f19107exv99w1.htm), [Genome Analyzer launch history](https://www.illumina.com/science/technology/next-generation-sequencing/illumina-sequencing-history.html) |
| 2008-05 | Valouev and colleagues demonstrated genome-scale SOLiD ligation sequencing with two-base encoding. [[14]](#ref-14) |
| 2008-11 | Bentley and colleagues demonstrated accurate human whole-genome sequencing using reversible-terminator SBS. [[15]](#ref-15) |
| 2008-11 | Eid and colleagues demonstrated real-time sequencing from individual polymerases in zero-mode waveguides. [[16]](#ref-16) |
| 2009-08 | Pushkarev and colleagues sequenced a human genome with the Helicos single-molecule platform. [[17]](#ref-17) |
| 2009-11 | Drmanac and colleagues reported DNA nanoball arrays with combinatorial probe-anchor ligation (cPAL). [[18]](#ref-18) |
| 2010-01 | Illumina introduced HiSeq 2000 for high-throughput SBS. [HiSeq 2000 announcement](https://sapac.illumina.com/company/news-center/press-releases/2010/1374339.html) |
| 2010-02 | Pacific Biosciences named ten North American early-access customers for its single-molecule real-time (SMRT) sequencing system. [Contemporary copy of the PacBio announcement, p. 41](https://www.mapa.gob.es/dam/mapa/contenido/ganaderia/temas/zootecnia/arca/razas/publicaciones-de-interes/libros/sanche1.pdf#page=41) |
| 2011-04 | Pacific Biosciences began commercial shipments of the PacBio RS. [PacBio shipment announcement](https://www.pacb.com/press_releases/pacific-biosciences-begins-shipments-of-commercial-pacbio-rs-systems/) |
| 2011-07 | Rothberg and colleagues described Ion Torrent semiconductor sequencing based on incorporation-associated hydrogen-ion release. [[19]](#ref-19) |
| 2012-02 | Oxford Nanopore presented MinION and GridION together with nanopore sequencing data at AGBT. [Oxford Nanopore company history](https://nanoporetech.com/about/history) |
| 2013-11 | Oxford Nanopore opened registration for the MinION Access Programme. [MinION programme announcement](https://nanoporetech.com/news/news-press-release-oxford-nanopore-announces-secondary-placing-divestment-illumina) |
| 2014-01 | Illumina introduced the NextSeq 500 and HiSeq X Ten systems. [NextSeq 500 announcement](https://sapac.illumina.com/company/news-center/press-releases/2014/1890697.html), [HiSeq X Ten announcement](https://sapac.illumina.com/company/news-center/press-releases/2014/1890696.html) |
| 2015-09 | Pacific Biosciences introduced Sequel, expanding SMRT sequencing capacity. [Sequel introduction](https://www.pacb.com/blog/introducing-the-sequel-system-the-scalable-platform-for-smrt-sequencing/) |
| 2017-01 | Illumina introduced the NovaSeq series for higher-throughput SBS. [NovaSeq announcement](https://www.illumina.com/company/news-center/press-releases/press-release-details.html?newsid=26631) |
| 2018-01 | Garalde and colleagues reported direct sequencing of native RNA on a nanopore array. [[29]](#ref-29) |
| 2018-10 | MGI introduced MGISEQ-T7, subsequently named DNBSEQ-T7, with four independently operated flow cells. [MGI launch announcement](https://global-mgitech.com/mgi-tech-introduces-groundbreaking-ultra-high-throughput-sequencer-mgiseq-t7-the-most-powerful-sequencer-to-date/) |
| 2019-04 | PacBio introduced Sequel II and SMRT Cell 8M. [Sequel II launch](https://investor.pacificbiosciences.com/news-releases/news-release-details/pacific-biosciences-launches-new-sequel-ii-system-featuring-8) |
| 2019-08 | Wenger and colleagues demonstrated accurate circular consensus long reads for human variant detection and genome assembly. [[20]](#ref-20) |
| 2021-12 | Oxford Nanopore announced Kit 12 and R10.4 flow cells, supporting Q20+ and duplex sequencing. [Nanopore Community Meeting announcement](https://www.ipgroupplc.com/news-and-events/portfolio-news/2021/2021-12-2) |
| 2022-03 | Element Biosciences introduced AVITI with avidity-based sequencing. [AVITI launch](https://www.elementbiosciences.com/news/element-launches-the-aviti-system-to-democratize-access-to-genomics) |
| 2022-03 | The Telomere-to-Telomere Consortium reported gapless assemblies of the 22 autosomes and chromosome X from CHM13, a cell line that lacks a Y chromosome. [[21]](#ref-21) |
| 2022-05 | Ultima Genomics introduced its open-wafer sequencing architecture and flow-based, mostly natural SBS. [Ultima platform announcement](https://www.ultimagenomics.com/blog/ultima-genomics-delivers-the-usd100-genome/) |
| 2022-09 | Illumina introduced the NovaSeq X series and XLEAP-SBS chemistry. [NovaSeq X launch](https://www.illumina.com/company/news-center/press-releases/press-release-details.html?newsid=8d04df3f-d9c1-4c85-8177-6ea604627ccd) |
| 2022-10 | PacBio introduced Revio for HiFi sequencing and announced external beta testing of Onso for short-read sequencing by binding. [Revio announcement](https://www.pacb.com/press_releases/pacbio-announces-revio-a-revolutionary-new-long-read-sequencing-system-designed-to-provide-15-times-more-hifi-data-and-human-genomes-at-scale-for-under-1000/), [Onso beta announcement](https://www.pacb.com/press_releases/pacbio-announces-onso-the-highly-accurate-short-read-sequencing-platform/) |
| 2023-02 | MGI announced DNBSEQ-T20×2 at AGBT. [Complete Genomics announcement](https://global-mgitech.com/complete-genomics-agbt-2023-dnbseq-t20x2-g99/) |
| 2023-05 | The Human Pangenome Reference Consortium reported a draft human pangenome based on phased diploid assemblies. [[22]](#ref-22) |
| 2023-05 | Arslan and colleagues described avidity sequencing using multivalent fluorescent reagents for base recognition. [[23]](#ref-23) |
| 2023-08 | Rhie and colleagues completed the Y chromosome from a different donor, HG002. Combining it with CHM13 provided a reference covering all 24 human chromosome types. [[30]](#ref-30) |
| 2024-10 | Illumina introduced the MiSeq i100 series of benchtop SBS instruments. [MiSeq i100 announcement](https://www.illumina.com/company/news-center/press-releases/press-release-details.html?newsid=7821) |
| 2024-11 | PacBio announced Vega for benchtop HiFi sequencing. [Vega announcement](https://www.pacb.com/press_releases/pacbio-unveils-the-vega-system-a-new-sequencing-platform-bringing-hifi-to-the-benchtop/) |
| 2025-02 | Roche introduced sequencing by expansion (SBX), encoding template sequences into expanded polymers for nanopore detection. [[24]](#ref-24) |
| 2025-10 | PacBio announced SPRQ-Nx development for Revio and Vega. [PacBio chemistry announcement](https://investor.pacificbiosciences.com/news-releases/news-release-details/pacbio-announces-major-advances-revio-and-vega-lower-genome-cost) |
| 2026-02 | Element Biosciences announced the VITARI high-throughput benchtop sequencing platform. [VITARI announcement](https://www.elementbiosciences.com/news/element-biosciences-introduces-vitari-redefining-what-high-throughput-sequencing-makes-possible) |
| 2026-02 | Ultima announced the UG200 series and Solaris 2.0 workflows. [UG200 announcement](https://www.prnewswire.com/news-releases/ultima-genomics-introduces-the-next-generation-of-sequencing-at-scale-with-the-launch-of-the-ug200-series-and-next-generation-solaris-2-0-workflows-delivering-higher-output-better-performance-and-more-flexible-wafer-configuratio-302694374.html) |
| 2026-05 | Oxford Nanopore presented PromethION Plus flow-cell developments and updates to RNA and base-modification sequencing. [London Calling technology update](https://nanoporetech.com/news/london-calling-technology-update) |
| 2026-06 | Roche launched AXELIOS 1, implementing nanopore detection of SBX reporter polymers. [AXELIOS 1 launch](https://diagnostics.roche.com/us/en/news-listing/2026/axelios-1-next-generation-sequencing-platform.html) |
| 2026-08 | PacBio began shipping SPRQ-Nx chemistry for Vega with a companion software update. [Vega shipment update](https://www.pacb.com/blog/sprq-nx-on-vega-raises-the-bar-for-benchtop-hifi-sequencing/) |
| 2026-10 | Ultima introduced paired-end sequencing for the UG200 with Solaris 2.0 Max chemistry. [Ultima ASHG update](https://www.ultimagenomics.com/events/ashg-2026/) |

## First-Generation Sequencing

### Chain-Termination Sequencing (Sanger)

Sanger sequencing uses DNA polymerase to extend a primer in the presence of normal deoxynucleoside triphosphates (dNTPs) and chain-terminating 2′,3′-dideoxynucleoside triphosphates (ddNTPs). Once a complementary ddNTP is incorporated, the absence of a 3′-hydroxyl group prevents formation of the next phosphodiester bond. A population of terminated extension products therefore records the positions of each base. [[7]](#ref-7)

1. **Template preparation and primer annealing.** Purified DNA is obtained from a suitable source, such as a plasmid or PCR product. Double-stranded templates are denatured before a single sequencing primer anneals to one strand. Template preparation precedes the sequencing reaction; PCR is one possible preparation method, not an intrinsic requirement of Sanger chemistry.
2. **Classical four-reaction format.** The template–primer complex is distributed among reactions containing all four dNTPs and one ddNTP species. Radiolabeling of the primer or incorporated nucleotides permits detection of the extension products. Each reaction produces a nested fragment ladder.
3. **Separation and interpretation.** Denaturing polyacrylamide gel electrophoresis separates the fragments by length. Reading from shortest to longest gives the **newly synthesized sequence beyond the primer, in the 5′→3′ direction**. Its reverse complement gives the corresponding segment of the template written 5′→3′.
4. **Automated dye-terminator format.** Distinguishable fluorescent labels on the four ddNTP species allow termination products to be generated in one reaction and separated together. Earlier automated approaches also used fluorescently labeled primers; dye-primer and dye-terminator chemistries are distinct. [[8]](#ref-8), [[9]](#ref-9)

Modern **cycle sequencing** uses repeated thermal cycles with a single primer to accumulate extension products approximately linearly. It differs from the exponential amplification of a conventional two-primer PCR. Cleanup removes residual dye terminators and other components before electrophoresis.

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/sanger_sequencing_steps_process_diagram.png" alt="Sanger chain termination and electrophoretic separation" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 1. In the four-lane schematic in step 7, the lowest band is in the T lane, followed by C and G. Reading all twelve bands upwards gives the extension product 5′-TCGAATGTCAGG-3′. The corresponding template segment is 5′-CCTGACATTCGA-3′. The panel at right shows a sequencing autoradiogram.*

### Capillary Electrophoresis and Base Calling

Capillary electrophoresis is a separation and detection implementation of Sanger sequencing, not an independent base-recognition chemistry. A fused-silica capillary contains a replaceable polymer matrix that separates denatured extension products according to length. [[10]](#ref-10)

1. **Injection.** An electric field introduces negatively charged DNA fragments into the capillary.
2. **Separation.** Fragments migrate through the sieving matrix; shorter fragments generally reach the detector before longer fragments.
3. **Fluorescence detection.** A laser excites the labels as fragments pass a detection window. Spectral separation and instrument calibration distinguish dye signals.
4. **Base calling.** Software interprets the fluorescence traces as a chromatogram and assigns base calls and quality estimates. Peak overlap, background, mobility differences, and declining resolution at the read ends affect interpretation.

Chromatogram displays commonly use green, blue, black, and red for A, C, G, and T. The software assigns these colors. Usable reads commonly span several hundred nucleotides and can approach 1 kb under favorable conditions. In an otherwise clean trace from a diploid sample, a heterozygous substitution can produce two peaks at one position. A heterozygous insertion or deletion shifts the two fragment ladders out of register, so overlapping peaks can persist downstream. [Yale Keck sequencing core trace guide](https://research.yale.edu/cores/keck-dna/sanger-sequencing-troubleshooting-guide)

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/capillary_sequencing_steps_process_diagram.png" alt="Dye-terminator sequencing and capillary electrophoresis" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 2. The panel labeled “PCR” depicts the dye-terminator reaction. A single sequencing primer produces the nested fragments. Two-primer PCR can supply the starting template in a separate step.*

### Chemical Cleavage Sequencing (Maxam–Gilbert)

Maxam–Gilbert sequencing reads the **end-labeled strand itself** by partial chemical cleavage. In the 1977 paper, the two purine reactions favored different bases, so relative band intensity helped distinguish A from G. The later **G, A+G, C, and C+T** lane scheme described below identifies bases by comparing which lanes contain a band at the same height. [[6]](#ref-6), [Maxam and Gilbert’s methods chapter](https://pubmed.ncbi.nlm.nih.gov/6246368/)

1. **End labeling.** A strand is labeled at a defined end, conventionally using a radioactive 5′ phosphate. Restriction cleavage and purification, or strand separation, yield a fragment with a single labeled reference end on the strand to be read.
2. **Partial base-selective treatment.** DNA is divided among four reactions. Dimethyl sulfate preferentially modifies guanine; formic acid promotes purine loss in the A+G reaction; hydrazine modifies pyrimidines; and hydrazine with high salt preferentially targets cytosine. Limited reaction conditions generate overlapping populations of singly cleaved molecules rather than exhaustive digestion.
3. **Backbone cleavage.** Piperidine treatment promotes cleavage at susceptible modified or abasic sites, generating labeled fragments of different lengths.
4. **Separation and detection.** Denaturing electrophoresis resolves the fragments, which are detected by autoradiography or phosphor imaging.
5. **Sequence interpretation.** Bands in both G and A+G lanes indicate G; an A+G band without a corresponding G band indicates A. Bands in both C and C+T indicate C; a C+T band without a C band indicates T. Reading from the shortest fragments upward reports successive readable positions of the labeled strand; with a 5′ label, the direction is 5′→3′.

The method is historically important but has limited routine use because of hazardous reagents, cumbersome labeling and handling, and poor scalability relative to automated enzymatic sequencing.

## Massively Parallel Sequencing of Clonally Amplified Templates

Clonal amplification concentrates copies of an individual library molecule at one spatial location, such as a surface cluster, bead, or DNA nanoball. The aggregate signal is interpreted as one template sequence. **PCR-free library preparation does not necessarily eliminate clonal amplification during sequencing.** The amplification mechanism and the base-recognition chemistry should therefore be described separately.

### Reversible-Terminator SBS (Solexa/Illumina)

Illumina SBS identifies nucleotides during controlled extension of clonally amplified DNA templates. Reversible termination restricts extension to one nucleotide per active strand per cycle, and optical imaging identifies the incorporated base. [[15]](#ref-15)

1. **Library construction.** DNA is prepared at an application-dependent insert length and supplied with sequencing adapters. Tagmentation combines fragmentation with the introduction of adapter sequences. Subsequent steps can complete the adapters and add sample indexes. Some workflows amplify the library by PCR. PCR-free preparation omits that amplification and still produces a library for cluster generation. Conventional RNA-seq on these instruments sequences cDNA derived from RNA.
2. **Cluster generation.** Library molecules bind to complementary surface oligonucleotides. Traditional non-patterned flow cells use bridge amplification; many patterned flow cells use exclusion amplification (ExAmp), which couples template seeding and amplification in defined nanowells. Lane number, flow-cell geometry, and loading configuration are instrument dependent.
3. **Cyclic incorporation and imaging.** Polymerase extends the primer by one reversibly terminated nucleotide. Imaging records the optical state of each cluster, and deblocking restores an extendable end. Illumina instruments use one-, two-, or four-channel detection depending on the model. On the two-channel NextSeq 500/550, red alone encodes C, green alone T, both channels A, and neither channel G. Loss of cluster signal can therefore produce excess G calls on this system. [Illumina NextSeq 500/550 imaging guide](https://knowledge.illumina.com/instrumentation/nextseq-500-550/instrumentation-nextseq-500-550-reference_material-list/000002078)
4. **Read and index acquisition.** Depending on the run configuration, the instrument acquires Read 1, index reads, and Read 2. Sample indexes assign reads to the libraries in a pool. The two reads of a pair start at opposite ends of the same insert and extend toward each other.

Strands in a cluster can fall behind the intended cycle (**phasing**) or advance ahead of it (**prephasing**). As the cluster falls out of step, signals from neighboring positions mix and base calls become harder to distinguish. Low library diversity, optical overlap between clusters, and index misassignment can also affect a run. [Illumina Library QC guide, p. 9](https://support.illumina.com/content/dam/illumina-support/documents/documentation/software_documentation/local-run-manager/local-run-manager-library-qc-workflow-guide-1000000057749-01.pdf#page=9)

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/illumina_sequencing_steps_process_diagram.png" alt="Illumina bridge amplification and paired-end SBS" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 3. Illumina bridge amplification, strand preparation, and paired-end reversible-terminator SBS.*

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/illumina_sequencing_reads_structure.png" alt="Illumina adapters indexes and paired-end read positions" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 4. P5 and P7 anchor the library to the flow cell. Read 1 and Read 2 start on opposite sides of the insert. The i5 and i7 sample indexes are read separately for demultiplexing. With unique dual indexing, a read with an unexpected index pair can be flagged as a possible index hop.* [Illumina dual-indexing guide](https://www.illumina.com/techniques/sequencing/ngs-library-prep/multiplexing/unique-dual-indexes.html)

### DNA Nanoball Sequencing (DNBSEQ, MGI)

DNBSEQ uses rolling-circle amplification (RCA) to produce DNA nanoballs from circular library templates. In **cPAS** (combinatorial probe-anchor synthesis), polymerase copies the template on a patterned array. The earlier Complete Genomics **cPAL** chemistry (combinatorial probe-anchor ligation) read DNA nanoballs by ligating probes. [[18]](#ref-18), [BGISEQ-500 authors’ correction](https://doi.org/10.1093/gigascience/giy144)

1. **Circularization.** An adapter-bearing single-stranded library molecule is circularized, commonly using a splint oligonucleotide and ligase. Residual linear molecules are removed according to the library protocol.
2. **DNB generation.** A strand-displacing polymerase repeatedly copies the original circular template, producing a concatemer that compacts into a DNA nanoball. Re-copying the original circle limits propagation of newly introduced copying errors compared with exponential amplification. Errors already present in the circular template, including earlier library-preparation errors, remain represented in its copies.
3. **Array loading.** DNBs bind to defined sites on a patterned array. Site geometry and surface chemistry favor single-DNB occupancy, but actual occupancy and usable read yield depend on loading conditions and quality filtering.
4. **Base detection.** In standard cPAS, polymerase incorporates a fluorescently labeled nucleotide and imaging identifies the base. An alternative evaluated on the DNBSEQ-G400RS, **CoolMPS**, incorporates an unlabeled, reversibly blocked nucleotide. A base-specific fluorescent antibody then binds the incorporated nucleotide for imaging. Antibody removal and deblocking prepare the next cycle. Both chemistries read copies within a DNA nanoball. [[35]](#ref-35)
5. **Paired-end acquisition.** Second-strand generation and strand-displacement steps provide a template for reading the opposite end. Detailed adapter and strand-processing configurations are kit dependent.

If library PCR produces several copies of a fragment before circularization, each copy can seed its own DNB. Those array sites can yield duplicate observations of the same starting molecule.

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/dnbseq_sequencing_steps_process_diagram.png" alt="DNBSEQ circularization amplification loading and sequencing" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 5. DNBSEQ circularization, rolling-circle replication, array loading, cPAS, and base calling.*

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/dnbseq_sequencing_library_structure.png" alt="DNBSEQ library preparation and DNA nanoball formation" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 6. Formation of single-stranded circular libraries and DNA nanoballs, with historical DNBSEQ instrument configurations.*

### Semiconductor SBS (Ion Torrent)

Ion Torrent measures local changes in hydrogen-ion concentration associated with nucleotide incorporation. The electrical signal is generated by a pH-sensitive semiconductor sensor, rather than by fluorescence or passage of DNA through a nanopore. [[19]](#ref-19)

1. Adapter-bearing library fragments are clonally amplified on beads, typically by emulsion PCR. Template-positive beads are enriched and loaded into sensor wells.
2. One nucleotide species is supplied per flow. If complementary to the template, it is incorporated by DNA polymerase; the resulting local pH change is detected beneath the well.
3. The nucleotide-flow order and measured electrical response are used to infer sequence. Remaining reagents are removed before subsequent flows.
4. Along a homopolymer (a run of the same base), polymerase can incorporate several identical nucleotides in one flow. The sensor estimates run length from the magnitude of the pH change. As the signals for neighboring run lengths overlap, a run of four bases can be called as three or five, producing an apparent deletion or insertion. [[19]](#ref-19)

The method uses unlabeled nucleotides and does not require optical imaging. Homopolymer-associated insertion/deletion errors, mixed-template wells, and reaction synchronization affect data quality.

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/ion_torrent_semiconductor_detection.jpg" alt="Ion Torrent incorporation-associated hydrogen-ion detection" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 7. Ion Torrent detects incorporation-associated hydrogen-ion release; signal amplitude reflects the number of nucleotides incorporated during a flow.*

### Pyrosequencing and the 454 Platform

Pyrosequencing measures pyrophosphate (PPi) released during DNA synthesis through a coupled light-producing reaction. Ronaghi and colleagues demonstrated PPi-based sequencing in 1996. Their 1998 four-enzyme implementation added apyrase to DNA polymerase, ATP sulfurylase, and luciferase so that successive nucleotide additions could be made in the same solution. [[11]](#ref-11), [[31]](#ref-31)

1. A sequencing primer anneals to a prepared single-stranded template. In targeted assays, a biotinylated PCR product can be captured on streptavidin-coated beads and strand-separated.
2. One nucleotide species is added at a time. Each incorporation event releases PPi.
3. ATP sulfurylase uses PPi and adenosine 5′-phosphosulfate (APS) to generate ATP. Luciferase uses ATP in a light-producing reaction involving luciferin.
4. The measured light signal provides an estimate of how many nucleotides were incorporated during that flow. Apyrase degrades residual ATP and unincorporated nucleotides in the conventional four-enzyme workflow.
5. Deoxyadenosine 5′-(α-thio)triphosphate (dATPαS) substitutes for dATP to reduce direct luciferase activation by the adenine nucleotide reagent.

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/pyrosequencing_steps_process_diagram.png" alt="Enzyme-coupled pyrosequencing reactions and pyrogram" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 8. In step 6 the nucleotide flows are G, C, T, A, G, C, T. The corresponding incorporation counts are 1, 1, 0, 1, 2, 2, 1, giving the newly synthesized sequence 5′-GCAGGCCT-3′. The first T flow produces no peak. One G flow reads the GG run as a single taller peak. In reversible-terminator SBS, reading the same GG takes two cycles.*

The **454 platform** adapted this chemistry to massively parallel sequencing. Fragmented, adapter-ligated molecules underwent emulsion PCR on capture beads. Enriched beads were loaded into PicoTiterPlate wells with signal-generating enzymes. Sequential nucleotide flows, reagent removal, and CCD imaging produced a pyrogram for each template. Bead amplification was clonal; the subsequent measurement was not single-molecule detection. Wash and enzyme configurations varied among implementations. [[13]](#ref-13)

Signal intensity is approximately related to the number of incorporations within the calibrated range, not perfectly proportional for arbitrarily long homopolymers. This limitation produced characteristic homopolymer-associated indel errors. The legacy 454 platform and targeted pyrosequencing assays should not be treated as interchangeable workflows.

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/roche_454_steps_process_diagram.png" alt="454 bead amplification and parallel pyrosequencing" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 9. The 454 workflow combines bead-based emulsion PCR, PicoTiterPlate loading, and parallel pyrosequencing.*

### Sequencing by Ligation (SOLiD)

Agencourt Personal Genomics developed the technology behind SOLiD (Sequencing by Oligonucleotide Ligation and Detection). Applied Biosystems acquired the company in 2006 and commercialized the system. Fluorescent probes hybridize next to a primer on clonally amplified templates. Ligase joins a matching probe to the primer, and imaging records its color. Cleavage prepares the product for another ligation. After several cycles, the extension product is removed and sequencing restarts with an offset primer. [[14]](#ref-14), [Agencourt founder’s account](https://publications.parliament.uk/pa/ld200809/ldselect/ldsctech/107/8110503.htm)

The classical two-base scheme maps 16 dinucleotides to four colors. Five primer offsets interleave the ligation measurements so that each internal base contributes to two adjacent color calls in the ordered read. A known base from the adapter provides the starting point for decoding. [[14]](#ref-14)

**Reading color space.** With an initial A, the bases `ACGT` give the transitions AC, CG, GT and the color codes `1 3 1`. Changing the internal G to A gives `ACAT` and changes two adjacent codes to give `1 1 3`. A single measurement error behaves differently. If the middle code alone changes from 3 to 2, direct decoding of `1 2 1` yields `ACTG`, with both downstream bases wrong. Aligning in color space preserves the distinction between these error patterns. [Applied Biosystems two-base encoding guide, Fig. 1](https://documents.thermofisher.com/TFS-Assets/LSG/Vector-Information/cms_058265.pdf#page=1)

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/solid_sequencing_steps_process_diagram.jpg" alt="SOLiD ligation cycles and two-base encoding" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 10. SOLiD probe ligation, imaging, cleavage, and primer offsets provide overlapping two-base sequence information.*

### Sequencing by Binding (SBB, Onso)

SBB separates **base recognition** from **nucleotide incorporation**. During interrogation, a fluorescent nucleotide forms a base-selective complex with polymerase and the template–primer substrate without incorporation. After imaging, the interrogation reagents are removed. The primer end is deblocked, and an unlabeled, reversibly blocked nucleotide is incorporated to advance the strand by one base. The next interrogation cycle then begins. [Onso chemistry diagram](https://www.pacb.com/wp-content/uploads/SBB-Product-note.pdf#page=1)

Thus, the detected fluorescent nucleotide is not the nucleotide covalently retained in the growing strand. Separation of recognition and extension permits different reaction conditions for these steps. Onso uses clonally amplified templates for short-read sequencing. In a targeted amplicon study, SBB reduced sequencing errors relative to uncorrected SBS and supported low-frequency variant detection. [[25]](#ref-25)

### Avidity Sequencing (Element AVITI)

Avidity sequencing uses multivalent fluorescent **avidites** to recognize bases without incorporating the detection reagent. Multiple nucleotide moieties bind matching polymerase–template complexes on nearby copies of the same sequence, stabilizing the optical signal. Avidite removal and a separate extension reaction advance the cycle. [[23]](#ref-23)

The published implementation captured circularized templates on the flow cell. Local rolling-circle amplification produced a **polony**, a cluster of copies from one template that can bind avidites. DNBSEQ forms its DNA nanoballs in solution before array loading. [[23]](#ref-23), [[35]](#ref-35)

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/avidity_sequencing_cycle_multivalent_recognition.png" alt="Avidity sequencing cycle and multivalent recognition" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 11. Panel a shows avidite binding, imaging, and a separate extension step. Panel b shows one avidite bound to multiple template copies in a polony. Panel c shows avidites bound to different polonies.* [Arslan et al., Fig. 1](https://doi.org/10.1038/s41587-023-01750-7)

### Flow-Based Mostly Natural SBS (Ultima)

In the Ultima method described by Simmons and colleagues, clonally amplified templates sit on an open wafer. Each flow supplies one nucleotide species, mostly in its natural, unlabeled form, with a small fluorescently labeled fraction. Several matching bases can be incorporated per strand during a flow. Optical imaging across the copies supplies the signal used to estimate run length. [[26]](#ref-26)

The open wafer provides a large reaction surface for parallel sequencing. Flow-signal estimation, homopolymer resolution, and synchronization among template copies are principal limitations.

## Single-Molecule Sequencing

### Single-Molecule Optical SBS (Helicos)

The Helicos HeliScope imaged fluorescent nucleotide incorporation on individual DNA templates attached to a flow cell. Successive images tracked the same template across nucleotide flows without clonal amplification. In the 2009 human genome study, raw reads averaged 33 nt and deletions were the most frequent error. This early instrument illustrates that single-molecule detection can also produce short reads. [[17]](#ref-17)

### Single-Molecule Real-Time Sequencing (PacBio)

SMRT sequencing observes DNA synthesis by an individual polymerase immobilized in a **zero-mode waveguide (ZMW)**. The confined observation volume limits fluorescence from freely diffusing reagents while permitting detection near the polymerase. Fluorophores attached to terminal phosphate groups generate distinguishable pulses during nucleotide interaction and incorporation; labeled phosphate products subsequently leave the active site. Continuous synthesis therefore does not require a separate imaging-and-deblocking cycle after each nucleotide. [[16]](#ref-16)

A **SMRTbell** template consists of a double-stranded DNA insert joined at both ends by hairpin adapters. The polymerase can traverse one insert strand, an adapter, the complementary strand, and the other adapter repeatedly. Template integrity, insert size, polymerase processivity, and acquisition duration influence the number of usable observations.

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/pacbio_sequencing_steps_process_diagram.png" alt="PacBio SMRTbell ZMW detection and polymerase kinetics" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 12. SMRTbell traversal in a ZMW generates fluorescence pulses and polymerase-kinetic information.*

#### Polymerase Reads, Subreads, CLR, CCS, and HiFi

| Term | Definition and interpretation |
| --- | --- |
| **Polymerase read** | The continuous sequence observed from one polymerase; it can include adapters and multiple traversals of the insert. |
| **Subread** | An insert observation between identified adapter regions, or a partial observation at a read boundary. It represents one traversal of one insert strand, not necessarily an independent biological molecule. |
| **Continuous long read (CLR)** | A historical sequencing mode emphasizing long individual observations with comparatively high single-pass error. CLR data can contain multiple subreads; the mode does not require exactly one template traversal. |
| **Circular consensus sequence (CCS)** | A per-molecule consensus inferred from repeated observations of the same SMRTbell template. This differs from a consensus across independently sampled molecules. |
| **HiFi read** | A quality-filtered CCS read. PacBio’s CCS software classifies reads with predicted read accuracy ≥99% (Q20, BAM tag `rq` ≥0.99) as HiFi. [CCS output definitions](https://ccs.how/faq/reads-bam.html) |

Additional passes give the consensus algorithm more observations of the same insert. Errors that recur in a particular sequence context can remain. In the 2019 Wenger study, CCS reads averaged 99.8% concordance with the Genome in a Bottle HG002 benchmark. Among the remaining disagreements, 92% were insertions or deletions in homopolymers. [[20]](#ref-20)

HiFi library insert lengths are selected to balance sequence span against sufficient repeated observations. Long-read whole-genome workflows commonly target inserts on the order of tens of kilobases, whereas targeted, microbial, and transcript applications can use other sizes. Wenger and colleagues demonstrated how accurate long reads support small-variant detection, structural-variant analysis, and assembly. [[20]](#ref-20)

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/pacbio_hifi_reads_structure.png" alt="PacBio repeated insert observations and HiFi consensus" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 13. Repeated SMRTbell observations are processed into subreads and a per-molecule HiFi consensus.*

#### Modification Signals and Limitations

Polymerase kinetics, including interpulse duration and pulse width, can contain information about base modifications. Modification calling depends on the modification type, model, sequence context, chemistry, and evidence available; a fluorescence base call alone is not a modification call. Native-DNA workflows preserve modification information that PCR or cDNA synthesis generally does not preserve in its original molecular form. [[27]](#ref-27)

SMRT sequencing does not require clonal template amplification for detection, although specific library workflows may include PCR. DNA damage, low library recovery, insufficient passes, residual context-dependent errors, and short molecules can affect usable yield and application performance.

### Direct Nanopore Sequencing (Oxford Nanopore Technologies)

Nanopore sequencing measures a time-dependent ionic current while a nucleic acid strand passes through a protein pore under an applied potential. A motor protein regulates strand motion. The local sequence context within the pore's sensing region modulates the current, and a computational basecaller infers the sequence from the resulting signal. A current level is not a universal one-to-one label for an isolated A, C, G, or T. [[28]](#ref-28)

1. **Library preparation.** Suitable adapters and motor-associated components are attached to prepared DNA or RNA. Native-DNA workflows can avoid PCR; amplified DNA and cDNA workflows are also possible.
2. **Capture and translocation.** A molecule is captured at an active pore. For double-stranded DNA, strand separation permits controlled passage of a single strand.
3. **Electrical measurement.** Electrodes and an application-specific integrated circuit (ASIC) record changes in ionic current. Basecalling models depend on pore chemistry, motor behavior, and the acquired signal.
4. **Sequence and modification inference.** Models infer canonical bases and, where supported, modifications from signal patterns. Read filtering and downstream alignment or assembly address residual uncertainty.

**Simplex** reads describe single-strand observations. **Duplex** basecalling combines the signals and base calls from the two complementary strands of one DNA molecule. A Dorado duplex BAM can contain the duplex call (`dx:i:1`) alongside its two simplex parents (`dx:i:-1`). At a locus spanned by all three records, they represent one sequenced molecule. A simplex read with no duplex call has `dx:i:0`. [Dorado duplex output definitions](https://software-docs.nanoporetech.com/dorado/1.3.1/basecaller/duplex/)

**Direct RNA sequencing** measures the RNA strand itself. In the RNA004 workflow, reverse transcription first produces a supporting cDNA strand. During sequencing, the RNA passes through the pore from its 3′ end toward its 5′ end. The basecaller reports the sequence in the conventional 5′→3′ orientation. If translocation ends early, the read can lack the transcript’s 5′ end. [[29]](#ref-29), [Oxford Nanopore direct RNA documentation](https://nanoporetech.com/resources/technique/splice-variation/document/direct-rna-sequencing-sqk-rna004)

Molecule integrity and library preparation influence the available read length. Within a long homopolymer, successive positions can present the same set of bases to the pore and produce similar currents. The time spent at that current helps the basecaller estimate run length, but the speed of translocation varies. Pore chemistry and the basecalling model therefore matter when comparing homopolymer errors. [[36]](#ref-36)

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/nanopore_sequencing_steps_process_diagram.png" alt="Motor-controlled nanopore translocation and ionic-current detection" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 14. Motor-controlled nucleic acid translocation through a nanopore modulates ionic current for sequence inference.*

### Sequencing by Expansion (SBX, Roche)

SBX uses a biochemical conversion step to encode a template sequence into an **Xpandomer**, a synthetic surrogate polymer carrying expanded reporter structures. A nanopore sensor detects the reporter pattern, which is decoded back into the biological sequence. The measured molecule is therefore different from the native DNA or RNA strand interrogated in direct nanopore sequencing. [[24]](#ref-24)

A polymerase builds the surrogate strand from four types of expandable nucleotide (X-NTP), each carrying a base-specific reporter. After synthesis, acid cleavage allows the reporter tethers to extend. The increased spacing makes successive reporters easier to distinguish while preserving the number of biological positions encoded. Conversion, detection, and decoding can each introduce errors. Detecting a native base modification requires a workflow that also encodes that information. [[24]](#ref-24), [Roche SBX technology overview](https://diagnostics.roche.com/global/en/diagnostics-insights/sbx-technology-overview.html)

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/sbx_xpandomer_synthesis_roche.png" alt="Roche SBX Xpandomer synthesis and expansion" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 15. Template-directed synthesis of an Xpandomer on a support. Following chemical expansion, light (hν) releases the product from the support for nanopore readout.* [Roche description of expansion and release](https://diagnostics.roche.com/us/en/article-listing/webinar-introductory-sequencing-by-expansion.html)

<div style="text-align: center; margin: 1em 0;">
<img src="../99_Assets/images/sbx_expanded_reporters_roche.png" alt="Biological sequence mapped to spatially separated SBX reporters" style="background: white; max-width: 100%; height: auto;" />
</div>

*Figure 16. SBX maps the template sequence onto spatially separated reporter units for nanopore detection.*

## Interpreting Sequencing Reads

**Read length and insert length.** In a 2 × 150 bp paired-end run, each mate reads up to 150 nt. With two full-length mates and a 250 bp insert, their sequences overlap by 50 bp after orienting them to the same strand. With a 400 bp insert, 100 bp in the middle are unsequenced. Both pairs still represent one library fragment each. If the insert is shorter than a single read, sequencing can continue into the adapter. [Illumina guide to short inserts](https://knowledge.illumina.com/library-preparation/general/library-preparation-general-reference_material-list/000003874)

**Read N50.** Sort reads from longest to shortest and add their lengths until the sum reaches at least half of all sequenced bases. The length of the read that crosses this threshold is the read N50. For reads of 10, 6, 4, 3, and 1 kb, the total is 24 kb. The second read takes the sum past 12 kb, so the read N50 is 6 kb and the median read length is 4 kb. [Long-read sequencing review, glossary](https://www.genome.gov/sites/default/files/media/files/2024-10/Long-read-human-genome-sequencing-and-its-applications.pdf#page=7)

**Base-call quality.** A FASTQ record pairs a read sequence with a quality score for each base. On the Phred scale, $Q = -10\log_{10}(p)$, where $p$ is the estimated probability that the base call is wrong. Q20 corresponds to 1%, Q30 to 0.1%, and Q40 to 0.01%. A run reported as “90% ≥Q30” has 90% of scored bases at or above Q30. [[32]](#ref-32), [[33]](#ref-33)

**Mapping quality.** The SAM/BAM field `MAPQ` describes the aligner’s confidence in the placement of a read. A read can have Q30 bases throughout and still map equally well to two copies of a repeat. Even with a confident placement, a difference from the reference can reflect a true allele. Measuring base-call accuracy therefore requires a benchmark that accounts for the sample’s sequence. [[20]](#ref-20), [SAM specification, alignment fields](https://samtools.github.io/hts-specs/SAMv1.pdf#page=8)

**Depth and breadth of coverage.** For a target of $G$ bases, let $d_i$ be the aligned depth at position $i$ after the chosen filters. Mean depth is $\sum_i d_i/G$, including positions with zero depth. Breadth at 10× is the fraction of target positions with $d_i \geq 10$. If half the target has 60× depth and half has zero, the mean is 30× and breadth at 10× is only 50%. Duplicate filtering and the treatment of overlapping mates affect the result. [[34]](#ref-34)

**Independent molecules.** Overlapping mates, repeated HiFi passes, and the strands of a duplex read each provide multiple observations of one library molecule. PCR can also generate many reads from one starting fragment. Some libraries attach a unique molecular identifier (UMI) before amplification. For example, twelve reads with the same UMI and fragment endpoints would ordinarily form one inferred molecule family. Different molecules can receive the same tag, and a sequencing error in the UMI can split a family. Sample indexes identify the pooled library, while UMIs help distinguish molecules within it. [[15]](#ref-15), [[20]](#ref-20), [[37]](#ref-37)

## Advantages and Limitations of Sequencing Technologies

| Technology | Principal mechanism | Advantages | Limitations |
| --- | --- | --- | --- |
| Sanger / capillary electrophoresis | ddNTP chain termination and length-based separation | Accurate sequence inspection for individual targets; directly interpretable chromatograms | Low throughput; mixed templates produce overlapping peaks; limited sensitivity to low-frequency alleles |
| Maxam–Gilbert | Base-selective cleavage of end-labeled DNA | Determines sequence without polymerase-mediated extension or a sequencing primer | Hazardous reagents, laborious handling, and poor scalability |
| Illumina | Reversible-terminator SBS on clonal clusters | Controlled single-base extension across many clusters, with paired-end reads from the same insert | Short fragments limit repeat resolution and the distance over which alleles can be phased. Within a cluster, loss of synchrony degrades base calls |
| DNBSEQ | Rolling-circle amplification and patterned-array imaging. Standard cPAS detects a labeled nucleotide and CoolMPS detects a bound antibody | Dense arrays of DNA nanoballs. Repeated copying of the original circle limits propagation of new copying errors | Short reads can map ambiguously. Library errors persist, and usable yield depends on DNB loading |
| Ion Torrent | Electrical detection of incorporation-associated pH changes | Unlabeled nucleotides; no fluorescence excitation or optical imaging | Homopolymer length estimation from signal amplitude; mixed-template wells and incomplete extension |
| Pyrosequencing / 454 | PPi release coupled to light production | Real-time incorporation detection; quantitative signals support targeted sequence analysis; 454 enabled parallelization | Homopolymer-associated indels; coupled enzyme reactions and reagent carryover complicate signal interpretation |
| SOLiD | Probe ligation with overlapping two-base encoding | Redundant dinucleotide interrogation supports error discrimination | Short reads, multi-stage ligation cycles, and complex color-space interpretation |
| SBB / Onso | Separate nucleotide recognition and extension | Independent optimization of recognition and incorporation; fluorescent interrogation reagents are not retained in the strand | Short-read span; binding, extension, synchronization, and library errors remain possible |
| Avidity / AVITI | Multivalent avidite recognition followed by separate extension | Stable multivalent binding supports strong optical signals and low detection-reagent consumption | Requires clonal polonies; limited molecular span and residual synchronization or sequence-context effects |
| Ultima mostly natural SBS | Sequential nucleotide flows over amplified templates on an open wafer | Large reaction surface; extension without a reversible-termination step at every base | Homopolymer and flow-signal estimation; synchronization errors; platform-specific data processing |
| Helicos HeliScope | Optical SBS on individual surface-bound molecules | Direct observation of incorporation without clonal amplification | Short reads and deletion errors limited alignment in repetitive regions |
| PacBio SMRT / HiFi | Single-polymerase fluorescence and circular consensus | Accurate long reads for repeats, haplotypes, and structural variants; kinetic information supports modification analysis | Insert length must allow sufficient passes; DNA damage and low library recovery reduce usable yield |
| Oxford Nanopore | Ionic-current sensing of individual DNA or RNA strands | Long and ultra-long DNA reads, direct RNA sequencing, and real-time acquisition. Native samples can retain modification signals | Molecule integrity limits read length. Run-length estimates depend on translocation speed, pore chemistry, and the basecalling model |
| SBX / AXELIOS 1 | Nanopore sensing of an expanded surrogate polymer | Expanded reporter spacing improves signal distinguishability and supports parallel electrical detection | Conversion and decoding introduce additional error sources; physical expansion does not increase biological read length |

For platform-specific data formats and processing, see the [PacBio SMRT sequencing](04-LRS-01-PacBio.md) and [Oxford Nanopore sequencing](04-LRS-02-Nanopore.md) notes.

## References

<a id="ref-1"></a>

1. Watson, J. D., & Crick, F. H. C. (1953). Molecular structure of nucleic acids: A structure for deoxyribose nucleic acid. *Nature*, 171, 737–738. [DOI](https://doi.org/10.1038/171737a0)

<a id="ref-2"></a>

2. Franklin, R. E., & Gosling, R. G. (1953). Molecular configuration in sodium thymonucleate. *Nature*, 171, 740–741. [DOI](https://doi.org/10.1038/171740a0)

<a id="ref-3"></a>

3. Wilkins, M. H. F., Stokes, A. R., & Wilson, H. R. (1953). Molecular structure of deoxypentose nucleic acids. *Nature*, 171, 738–740. [DOI](https://doi.org/10.1038/171738a0)

<a id="ref-4"></a>

4. Holley, R. W., et al. (1965). Structure of a ribonucleic acid. *Science*, 147, 1462–1465. [DOI](https://doi.org/10.1126/science.147.3664.1462)

<a id="ref-5"></a>

5. Sanger, F., & Coulson, A. R. (1975). A rapid method for determining sequences in DNA by primed synthesis with DNA polymerase. *Journal of Molecular Biology*, 94, 441–448. [DOI](https://doi.org/10.1016/0022-2836(75)90213-2)

<a id="ref-6"></a>

6. Maxam, A. M., & Gilbert, W. (1977). A new method for sequencing DNA. *Proceedings of the National Academy of Sciences USA*, 74, 560–564. [DOI](https://doi.org/10.1073/pnas.74.2.560)

<a id="ref-7"></a>

7. Sanger, F., Nicklen, S., & Coulson, A. R. (1977). DNA sequencing with chain-terminating inhibitors. *Proceedings of the National Academy of Sciences USA*, 74, 5463–5467. [DOI](https://doi.org/10.1073/pnas.74.12.5463)

<a id="ref-8"></a>

8. Smith, L. M., et al. (1986). Fluorescence detection in automated DNA sequence analysis. *Nature*, 321, 674–679. [DOI](https://doi.org/10.1038/321674a0)

<a id="ref-9"></a>

9. Prober, J. M., et al. (1987). A system for rapid DNA sequencing with fluorescent chain-terminating dideoxynucleotides. *Science*, 238, 336–341. [DOI](https://doi.org/10.1126/science.2443975)

<a id="ref-10"></a>

10. Swerdlow, H., & Gesteland, R. (1990). Capillary gel electrophoresis for rapid, high resolution DNA sequencing. *Nucleic Acids Research*, 18, 1415–1419. [DOI](https://doi.org/10.1093/nar/18.6.1415)

<a id="ref-11"></a>

11. Ronaghi, M., Karamohamed, S., Pettersson, B., Uhlén, M., & Nyrén, P. (1996). Real-time DNA sequencing using detection of pyrophosphate release. *Analytical Biochemistry*, 242, 84–89. [DOI](https://doi.org/10.1006/abio.1996.0432)

<a id="ref-12"></a>

12. International Human Genome Sequencing Consortium. (2004). Finishing the euchromatic sequence of the human genome. *Nature*, 431, 931–945. [DOI](https://doi.org/10.1038/nature03001)

<a id="ref-13"></a>

13. Margulies, M., et al. (2005). Genome sequencing in microfabricated high-density picolitre reactors. *Nature*, 437, 376–380. [DOI](https://doi.org/10.1038/nature03959)

<a id="ref-14"></a>

14. Valouev, A., et al. (2008). A high-resolution, nucleosome position map of C. elegans reveals a lack of universal sequence-dictated positioning. *Genome Research*, 18, 1051–1063. [DOI](https://doi.org/10.1101/gr.076463.108)

<a id="ref-15"></a>

15. Bentley, D. R., et al. (2008). Accurate whole human genome sequencing using reversible terminator chemistry. *Nature*, 456, 53–59. [DOI](https://doi.org/10.1038/nature07517)

<a id="ref-16"></a>

16. Eid, J., et al. (2009). Real-time DNA sequencing from single polymerase molecules. *Science*, 323, 133–138. [DOI](https://doi.org/10.1126/science.1162986)

<a id="ref-17"></a>

17. Pushkarev, D., Neff, N. F., & Quake, S. R. (2009). Single-molecule sequencing of an individual human genome. *Nature Biotechnology*, 27, 847–850. [DOI](https://doi.org/10.1038/nbt.1561)

<a id="ref-18"></a>

18. Drmanac, R., et al. (2010). Human genome sequencing using unchained base reads on self-assembling DNA nanoarrays. *Science*, 327, 78–81. [DOI](https://doi.org/10.1126/science.1181498)

<a id="ref-19"></a>

19. Rothberg, J. M., et al. (2011). An integrated semiconductor device enabling non-optical genome sequencing. *Nature*, 475, 348–352. [DOI](https://doi.org/10.1038/nature10242)

<a id="ref-20"></a>

20. Wenger, A. M., et al. (2019). Accurate circular consensus long-read sequencing improves variant detection and assembly of a human genome. *Nature Biotechnology*, 37, 1155–1162. [DOI](https://doi.org/10.1038/s41587-019-0217-9)

<a id="ref-21"></a>

21. Nurk, S., et al. (2022). The complete sequence of a human genome. *Science*, 376, 44–53. [DOI](https://doi.org/10.1126/science.abj6987)

<a id="ref-22"></a>

22. Liao, W.-W., et al. (2023). A draft human pangenome reference. *Nature*, 617, 312–324. [DOI](https://doi.org/10.1038/s41586-023-05896-x)

<a id="ref-23"></a>

23. Arslan, S., et al. (2024). Sequencing by avidity enables high accuracy with low reagent consumption. *Nature Biotechnology*, 42, 132–138. [DOI](https://doi.org/10.1038/s41587-023-01750-7)

<a id="ref-24"></a>

24. Kokoris, M., et al. (2025). Sequencing by Expansion (SBX)—a novel, high-throughput single-molecule sequencing technology. *bioRxiv*, 2025.02.19.639056. Preprint. [DOI](https://doi.org/10.1101/2025.02.19.639056)

<a id="ref-25"></a>

25. Allender, C. J., et al. (2024). Sequencing by binding rivals SMOR error-corrected sequencing by synthesis technology for accurate detection and quantification of minor (<0.1%) subpopulation variants. *BMC Genomics*, 25, 789. [DOI](https://doi.org/10.1186/s12864-024-10697-1)

<a id="ref-26"></a>

26. Simmons, S. K., et al. (2023). Mostly natural sequencing-by-synthesis for scRNA-seq using Ultima sequencing. *Nature Biotechnology*, 41, 204–211. [DOI](https://doi.org/10.1038/s41587-022-01452-6)

<a id="ref-27"></a>

27. Flusberg, B. A., et al. (2010). Direct detection of DNA methylation during single-molecule, real-time sequencing. *Nature Methods*, 7, 461–465. [DOI](https://doi.org/10.1038/nmeth.1459)

<a id="ref-28"></a>

28. Jain, M., et al. (2018). Nanopore sequencing and assembly of a human genome with ultra-long reads. *Nature Biotechnology*, 36, 338–345. [DOI](https://doi.org/10.1038/nbt.4060)

<a id="ref-29"></a>

29. Garalde, D. R., et al. (2018). Highly parallel direct RNA sequencing on an array of nanopores. *Nature Methods*, 15, 201–206. [DOI](https://doi.org/10.1038/nmeth.4577)

<a id="ref-30"></a>

30. Rhie, A., et al. (2023). The complete sequence of a human Y chromosome. *Nature*, 621, 344–354. [DOI](https://doi.org/10.1038/s41586-023-06457-y)

<a id="ref-31"></a>

31. Ronaghi, M., Uhlén, M., & Nyrén, P. (1998). A sequencing method based on real-time pyrophosphate. *Science*, 281, 363, 365. [DOI](https://doi.org/10.1126/science.281.5375.363)

<a id="ref-32"></a>

32. Ewing, B., & Green, P. (1998). Base-calling of automated sequencer traces using phred. II. Error probabilities. *Genome Research*, 8, 186–194. [DOI](https://doi.org/10.1101/gr.8.3.186)

<a id="ref-33"></a>

33. Cock, P. J. A., et al. (2010). The Sanger FASTQ file format for sequences with quality scores, and the Solexa/Illumina FASTQ variants. *Nucleic Acids Research*, 38, 1767–1771. [DOI](https://doi.org/10.1093/nar/gkp1137)

<a id="ref-34"></a>

34. Pedersen, B. S., & Quinlan, A. R. (2018). Mosdepth: quick coverage calculation for genomes and exomes. *Bioinformatics*, 34, 867–868. [DOI](https://doi.org/10.1093/bioinformatics/btx699)

<a id="ref-35"></a>

35. Fehlmann, T., et al. (2021). CoolMPS: evaluation of antibody labeling based massively parallel non-coding RNA sequencing. *Nucleic Acids Research*, 49, e10. [DOI](https://doi.org/10.1093/nar/gkaa1122)

<a id="ref-36"></a>

36. Kovaka, S., et al. (2025). Uncalled4 improves nanopore DNA and RNA modification detection via fast and accurate signal alignment. *Nature Methods*, 22, 681–691. [DOI](https://doi.org/10.1038/s41592-025-02631-4)

<a id="ref-37"></a>

37. Smith, T., Heger, A., & Sudbery, I. (2017). UMI-tools: modeling sequencing errors in Unique Molecular Identifiers to improve quantification accuracy. *Genome Research*, 27, 491–499. [DOI](https://doi.org/10.1101/gr.209601.116)
