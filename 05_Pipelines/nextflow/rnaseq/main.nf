nextflow.enable.dsl = 2

// Quote individual filesystem arguments; *_params are trusted shell fragments.
def q(value) { "'" + value.toString().replace("'", "'\\''") + "'" }
def argsFor(paths) { paths.collect { q(it) }.join(' ') }
def paired() { params.layout == 'PE' }
def strand(first, second, other) {
    [fr_firststrand:first, fr_secondstrand:second, unstranded:other][params.library_strand]
}
def options(value, allowed) {
    def items = value instanceof Collection ? value : (value ? value.toString().split(',').toList() : [])
    items = items.collect { it.trim() }
    if (!allowed.containsAll(items)) error "Unsupported choice in ${items}. Expected ${allowed}"
    return items
}
def homePath(value) { value.toString().replaceFirst('^~/', System.getProperty('user.home') + '/') }

process RAW_STATS {
    cpus { Math.min(reads.size(), 4) }
    publishDir "${params.output_dir}/01_stats", mode: 'copy'
    input:
    path reads, arity: '1..*'
    output:
    path 'raw_reads.stats.tsv'
    script:
    """
    seqkit stats -j ${task.cpus} -a -b -T --quiet ${argsFor(reads)} > raw_reads.stats.tsv
    """
}

process TRIM {
    tag "$id"
    cpus params.threads
    publishDir "${params.output_dir}/logs", pattern: '*.log', mode: 'copy'
    publishDir "${params.output_dir}/02_clean", pattern: '*.summary', mode: 'copy'
    input:
    tuple val(id), path(reads, stageAs: 'raw/*', arity: '1..2')
    output:
    tuple val(id), path('clean/*.fq.gz', arity: '1..2'), emit: clean
    path '*.log', emit: log
    path '*.summary', optional: true
    script:
    def pe = paired()
    def n = params.min_read_len ?: (pe ? 36 : (params.trim_tool == 'trimmomatic' ? 20 : 25))
    def extra = params.trim_params ?: ''
    def out1 = pe ? "clean/${id}_R1.fq.gz" : "clean/${id}.fq.gz"
    def out2 = "clean/${id}_R2.fq.gz"
    def log = "${params.trim_tool}.${id}.log"
    switch (params.trim_tool) {
        case 'trim_galore':
            def max = params.max_read_len ? "--max_length ${params.max_read_len}" : ''
            def move = pe ? "mv ${id}_val_1.fq.gz $out1 && mv ${id}_val_2.fq.gz $out2" : "mv ${id}_trimmed.fq.gz $out1"
            return """
            mkdir clean
            trim_galore --cores ${Math.max(1, task.cpus - 2)} ${params.adapters ?: ''} ${pe ? '--paired' : ''} \
                --phred33 --gzip -q 20 --stringency 1 -e 0.1 --length $n $max $extra \
                --basename $id -o . ${argsFor(reads)} > $log 2>&1
            $move
            """
        case 'trimmomatic':
            def adapter = homePath(params.adapters ?: '~/miniconda3/envs/ngstools/share/trimmomatic/adapters/TruSeq3-PE-2.fa')
            def clip = q("ILLUMINACLIP:${adapter}:2:30:10" + (pe ? ':2:True' : ''))
            def max = params.max_read_len ? "CROP:${params.max_read_len}" : ''
            def dest = pe ? "$out1 unpaired1.fq.gz $out2 unpaired2.fq.gz" : out1
            return """
            mkdir clean
            trimmomatic ${params.layout} -phred33 -threads ${task.cpus} -summary ${id}.summary \
                ${argsFor(reads)} $dest $clip SLIDINGWINDOW:5:20 LEADING:20 TRAILING:20 \
                $extra MINLEN:$n $max > $log 2>&1
            """
        case 'cutadapt':
            return """
            mkdir clean
            cutadapt -j ${task.cpus} -q 20 --trim-n --strip-suffix=/1 --strip-suffix=/2 -m 25 -M 150 \
                -a AGATCGGAAGAGCACACGTCTGAACTCCAG -A AGATCGGAAGAGCGTCGTGTAGGGAAAGAG \
                -o trim1.fq.gz -p trim2.fq.gz ${argsFor(reads)} > $log 2>&1
            cutadapt -j ${task.cpus} -q 20 -m 20 --action=trim -u 8 -u -4 -U -8 -U 4 \
                --rename='{id}_{r1.cut_prefix} {comment}' -o $out1 -p $out2 \
                trim1.fq.gz trim2.fq.gz >> $log 2>&1
            """
    }
}

process FASTQC {
    tag "$id"
    cpus { paired() ? 2 : 1 }
    publishDir "${params.output_dir}/02_clean", mode: 'copy'
    input:
    tuple val(id), path(reads, arity: '1..2')
    output:
    path '*_fastqc.zip', emit: zip
    path '*_fastqc.html'
    script:
    "fastqc -t ${task.cpus} -q -o . ${argsFor(reads)}"
}

process REMOVE_RNA {
    tag "$id"
    cpus { params.threads + 1 }
    publishDir "${params.output_dir}/02_clean_remove", pattern: '*.log', mode: 'copy'
    input:
    tuple val(id), path(reads, stageAs: 'clean/*', arity: '1..2')
    path index
    output:
    tuple val(id), path('filtered/*.fq.gz', arity: '1..2'), emit: reads
    path "${id}.log", emit: log
    script:
    def opts = paired() ? "--un-conc-gz filtered/${id}_R%.fq.gz -1 ${q(reads[0])} -2 ${q(reads[1])}" : "--un-gz filtered/${id}.fq.gz -U ${q(reads[0])}"
    """
    mkdir filtered
    bowtie2 -p ${task.cpus - 1} -x ${q(index.toString() + '/' + params.rna_type)} \
        --no-unal $opts 2> ${id}.log | samtools view -@ 1 -b -o ${id}.rRNA.bam
    """
}

process ALIGN {
    tag "$id"
    cpus { params.align_tool == 'star' ? 8 : params.threads + 1 }
    publishDir "${params.output_dir}/03_align", mode: 'copy'
    input:
    tuple val(id), path(reads, arity: '1..2')
    path index
    output:
    tuple val(id), path('*.bam'), emit: bam
    path '*.summary', optional: true, emit: summary
    path '*Log.final.out', optional: true, emit: starlog
    path '*.log', emit: log
    script:
    def extra = params.align_params ?: ''
    if (params.align_tool == 'star') {
        def tagOpt = params.denovo_tool ? '--outSAMstrandField intronMotif' : ''
        return """
        STAR --runThreadN ${task.cpus} --genomeDir ${q(index)} --readFilesIn ${argsFor(reads)} \
            $extra --outSAMattributes All --outSAMtype BAM Unsorted $tagOpt \
            --readFilesCommand zcat --outTmpDir STARtmp --outFileNamePrefix ${id}. > star.${id}.log 2>&1
        """
    }
    def lib = paired() ? strand('RF','FR','') : strand('R','F','')
    def mates = paired() ? "-1 ${q(reads[0])} -2 ${q(reads[1])}" : "-U ${q(reads[0])}"
    """
    hisat2 -p ${task.cpus - 1} -x ${q(index.toString() + '/genome')} ${lib ? "--rna-strandness $lib" : ''} \
        $extra ${params.denovo_tool ? '--dta' : ''} $mates --new-summary --summary-file ${id}.summary \
        2> hisat2.${id}.log | samtools sort -@ 1 -n -O bam -o ${id}.bam
    """
}

process FEATURECOUNTS {
    cpus { Math.min(bams.size(), params.threads) }
    publishDir "${params.output_dir}/04_counts", mode: 'copy'
    input:
    path bams, arity: '1..*'
    path gtf
    output:
    path 'featureCounts.tsv'
    path 'featureCounts.tsv.summary', emit: summary
    script:
    def flags = paired() ? '-p --countReadPairs -C' : ''
    """
    featureCounts -T ${task.cpus} --primary $flags ${params.count_params ?: ''} -s ${strand(2,1,0)} \
        -g gene_id -t ${params.rna_type == 'ncrna' ? 'CDS' : 'exon'} --extraAttributes gene_name,gene_type \
        -a ${q(gtf)} -o featureCounts.tsv ${argsFor(bams)}
    """
}

process HTSEQ {
    tag "$id"
    publishDir "${params.output_dir}/04_counts", mode: 'copy'
    input:
    tuple val(id), path(bam)
    path gtf
    output:
    path "${id}.tsv"
    script:
    """
    htseq-count -f bam -r name -a 10 -m union --nonunique none \
        -t ${params.rna_type == 'ncrna' ? 'CDS' : 'exon'} -i gene_id -s ${strand('reverse','yes','no')} \
        --additional-attr=gene_name --additional-attr=gene_type --secondary-alignments=ignore \
        --supplementary-alignments=ignore -c ${id}.tsv ${q(bam)} ${q(gtf)}
    """
}

process SALMON {
    tag "$id"
    cpus params.threads
    publishDir "${params.output_dir}/05_salmon", mode: 'copy'
    input:
    tuple val(id), path(reads, arity: '1..2')
    path index
    output:
    path "${id}", emit: result
    path "${id}.log", emit: log
    script:
    def mates = paired() ? "-1 ${q(reads[0])} -2 ${q(reads[1])}" : "-r ${q(reads[0])}"
    "salmon quant -p ${task.cpus} -i ${q(index)} -l A --gcBias $mates -o ${id} > ${id}.log 2>&1"
}

process KALLISTO {
    tag "$id"
    cpus params.threads
    publishDir "${params.output_dir}/05_kallisto", mode: 'copy'
    input:
    tuple val(id), path(reads, arity: '1..2')
    path index
    output:
    path "${id}", emit: result
    path "${id}.log", emit: log
    script:
    """
    kallisto quant -t ${task.cpus} -i ${q(index)} ${strand('--rf-stranded','--fr-stranded','')} \
        ${paired() ? '' : '--single -l 200 -s 30'} -o ${id} ${argsFor(reads)} > ${id}.log 2>&1
    """
}

process STRINGTIE {
    tag "$id"
    cpus { params.threads + 1 }
    publishDir "${params.output_dir}/07_stringtie", mode: 'copy'
    input:
    tuple val(id), path(bam, stageAs: 'input/*')
    path annotation
    output:
    tuple val(id), path("${id}.bam"), emit: bam
    path "${id}.gtf", emit: gtf
    script:
    """
    samtools sort -@ 1 -O bam -o ${id}.bam ${q(bam)}
    stringtie -p ${task.cpus - 1} -G ${q(annotation)} ${strand('--rf','--fr','')} -o ${id}.gtf ${id}.bam
    """
}

process MERGE {
    publishDir "${params.output_dir}/07_stringtie", mode: 'copy'
    input:
    path assemblies, stageAs: 'assemblies/*', arity: '1..*'
    path annotation
    output:
    path 'merge.gtf'
    script:
    "stringtie --merge -G ${q(annotation)} -o merge.gtf ${argsFor(assemblies)}"
}

process STRINGTIE_COUNT {
    tag "$id"
    cpus params.threads
    publishDir "${params.output_dir}/07_stringtie", mode: 'copy'
    input:
    tuple val(id), path(bam)
    path merged
    output:
    path "${id}.count.gtf"
    path "${id}", emit: tables
    script:
    """
    stringtie -p ${task.cpus} -e -G ${q(merged)} ${strand('--rf','--fr','')} \
        -b ${id} -o ${id}.count.gtf ${q(bam)}
    """
}

process MULTIQC {
    publishDir params.output_dir, mode: 'copy'
    input:
    path reports, stageAs: 'reports/item????/*'
    output:
    path 'multiqc_report.html'
    path 'multiqc_data'
    script:
    "multiqc reports -f -o ."
}

workflow {
    if (!params.layout || !params.trim_tool || !params.align_tool || !params.library_strand)
        error 'layout, trim_tool, align_tool and library_strand must have a value'
    options(params.layout, ['PE','SE'])
    options(params.trim_tool, paired() ? ['trim_galore','trimmomatic','cutadapt'] : ['trim_galore','trimmomatic'])
    options(params.align_tool, ['star','hisat2'])
    options(params.library_strand, ['fr_firststrand','fr_secondstrand','unstranded'])
    options(params.denovo_tool, ['stringtie'])
    counts = options(params.count_tool, ['featureCounts','htseq'])
    quants = options(params.quant_tool, ['salmon','kallisto'])
    if (!params.threads || params.threads < 1) error 'threads must be positive'
    if (!params.genome && (params.is_rm_rna || counts || quants || params.denovo_tool))
        error 'Set genome to the reference root containing index/'
    ref = params.genome ? file(homePath(params.genome)).resolve('index') : null

    // Build pairs by sample key; reject incomplete pairs before submitting tasks.
    suffix = paired() ? ~/_R([12])\.fq\.gz$/ : ~/\.fq\.gz$/
    sources = files(homePath(params.input_dir) + (paired() ? '/*_R[12].fq.gz' : '/*.fq.gz'))
    if (!sources) error "No ${params.layout} FASTQs found in ${params.input_dir}"
    samples = sources.groupBy { it.name.replaceFirst(suffix, '') }.sort()
    samples.each { id, mates ->
        if (!(id ==~ /[a-zA-Z0-9][a-zA-Z0-9_.-]*/)) error "Invalid sample ID: ${id}"
        if (mates.size() != (paired() ? 2 : 1)) error "Incomplete FASTQ set for ${id}: ${mates}"
    }
    raw = channel.fromList(samples.collect { id, mates -> tuple(id, mates.sort { it.name }) })
    RAW_STATS(raw.map { id, mates -> mates }.collect())
    TRIM(raw)
    FASTQC(TRIM.out.clean)
    qc = RAW_STATS.out.mix(FASTQC.out.zip.flatten(), TRIM.out.log)
    reads = TRIM.out.clean
    if (params.is_rm_rna && (counts || quants || params.denovo_tool)) {
        REMOVE_RNA(reads, file(ref.resolve('bowtie2_index'), checkIfExists: true))
        reads = REMOVE_RNA.out.reads
        qc = qc.mix(REMOVE_RNA.out.log)
    }
    if (counts || params.denovo_tool) {
        idx = params.align_tool == 'hisat2' ? 'hisat2_index' : (params.ercc ? 'star_ercc_index' : 'star_index')
        ALIGN(reads, file(ref.resolve(idx), checkIfExists: true))
        qc = qc.mix(ALIGN.out.summary, ALIGN.out.starlog)
    }
    if (counts) {
        annotation = file(ref.resolve(params.ercc ? 'genome_ercc.gtf' : 'genome.gtf'), checkIfExists: true)
        if ('featureCounts' in counts) {
            FEATURECOUNTS(ALIGN.out.bam.map { id, bam -> bam }.toSortedList { it.name }, annotation)
            qc = qc.mix(FEATURECOUNTS.out.summary)
        }
        if ('htseq' in counts) {
            HTSEQ(ALIGN.out.bam, annotation)
            qc = qc.mix(HTSEQ.out)
        }
    }
    if ('salmon' in quants) {
        SALMON(reads, file(ref.resolve('salmon_index'), checkIfExists: true))
        qc = qc.mix(SALMON.out.result, SALMON.out.log)
    }
    if ('kallisto' in quants) {
        KALLISTO(reads, file(ref.resolve('kallisto_index/transcriptome'), checkIfExists: true))
        qc = qc.mix(KALLISTO.out.result, KALLISTO.out.log)
    }
    if (params.denovo_tool) {
        genes = file(ref.resolve('genome.gtf'), checkIfExists: true)
        STRINGTIE(ALIGN.out.bam, genes)
        MERGE(STRINGTIE.out.gtf.toSortedList { it.name }, genes)
        // Broadcast the single merged annotation to every sample.
        STRINGTIE_COUNT(STRINGTIE.out.bam, MERGE.out)
        qc = qc.mix(STRINGTIE_COUNT.out.tables)
    }
    MULTIQC(qc.collect())
}
