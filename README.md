# Nextflow DSL2 Variant Calling Pipeline

A modular, reproducible **Nextflow DSL2** genomics pipeline (`BWA-MEM` + `SAMtools` + `BCFtools`) with **Docker** and **Conda** environment specifications for detecting and filtering **SNPs** and **Indels** into VCF format.

## Workflow Steps (`main.nf`)
1. **INDEX_REF:** Builds `bwa index` and `samtools faidx` for the reference FASTA
2. **ALIGN_AND_SORT:** Aligns reads with `bwa mem`, sorts to BAM with `samtools sort`, and indexes with `samtools index`
3. **CALL_VARIANTS:** Calls SNPs and Indels with `bcftools mpileup` piped into `bcftools call -mv`
4. **FILTER_VARIANTS:** Soft-filters low-confidence variants (`QUAL < 150` tagged as `LowQual`) and publishes outputs to `results/`

## Verified Output (`results/patient_1_filtered.vcf`)

| CHROM | POS | REF | ALT | QUAL | FILTER |
| :--- | ---: | :--- | :--- | ---: | :--- |
| TP53_region | 400 | A | G | 182.416 | PASS |
| TP53_region | 950 | A | G | 129.393 | LowQual |
| TP53_region | 1399 | CAG | C | 183.384 | PASS |

## Repository Structure
- `main.nf`: Complete Nextflow DSL2 workflow
- `nextflow.config`: Parameters and `standard` / `docker` profiles
- `Dockerfile`: Container specification with `bwa`, `samtools`, and `bcftools`
- `environment.yml`: Conda environment specification
- `data/`: Sample 2,000 bp `TP53` reference and 300-read diploid test FASTQ
- `results/`: Published raw and filtered VCF outputs

## How to Run
- Local Conda environment: `nextflow run main.nf`
- Resume from cache: `nextflow run main.nf -resume`
- With Docker: `nextflow run main.nf -profile docker`

## Author
**Mohamed Hossam** - Biotechnology & Bioinformatics
