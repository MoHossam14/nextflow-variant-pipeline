params.ref      = "data/tp53_ref.fa"
params.reads    = "data/patient_1.fastq"
params.outdir   = "results"
params.min_qual = 150

process INDEX_REF {
    input:
    path ref

    output:
    tuple path(ref), path("${ref}.*")

    script:
    """
    bwa index ${ref}
    samtools faidx ${ref}
    """
}

process ALIGN_AND_SORT {
    input:
    tuple path(ref), path(idx_files)
    path reads

    output:
    tuple path("${reads.baseName}.sorted.bam"), path("${reads.baseName}.sorted.bam.bai")

    script:
    """
    bwa mem ${ref} ${reads} | samtools sort -o ${reads.baseName}.sorted.bam -
    samtools index ${reads.baseName}.sorted.bam
    """
}

process CALL_VARIANTS {
    publishDir "${params.outdir}", mode: 'copy'

    input:
    tuple path(ref), path(idx_files)
    tuple path(bam), path(bai)

    output:
    path "${bam.simpleName}.vcf"

    script:
    """
    bcftools mpileup -Ou -f ${ref} ${bam} | bcftools call -mv -Ov -o ${bam.simpleName}.vcf
    """
}

process FILTER_VARIANTS {
    publishDir "${params.outdir}", mode: 'copy'

    input:
    path vcf

    output:
    path "${vcf.baseName}_filtered.vcf"

    script:
    """
    bcftools filter -s LowQual -e 'QUAL < ${params.min_qual}' ${vcf} -o ${vcf.baseName}_filtered.vcf
    """
}

workflow {
    ref_ch   = Channel.fromPath(params.ref, checkIfExists: true)
    reads_ch = Channel.fromPath(params.reads, checkIfExists: true)

    indexed_ch  = INDEX_REF(ref_ch)
    aligned_ch  = ALIGN_AND_SORT(indexed_ch, reads_ch)
    raw_vcf_ch  = CALL_VARIANTS(indexed_ch, aligned_ch)
    FILTER_VARIANTS(raw_vcf_ch)
}
