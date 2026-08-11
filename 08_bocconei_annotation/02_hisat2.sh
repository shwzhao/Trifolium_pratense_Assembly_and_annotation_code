#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.hisat2.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

thread=28
# Trifolium_bocconei.hap1.renamed.fa.new.masked
ref=Trifolium_bocconei_hap1_renamed
wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Trifolium_bocconei

sample=ERR13962546

R1=${sample}_1.qc.fastq
R2=${sample}_2.qc.fastq

hisat2 \
  --new-summary \
  --summary-file ${wkdir}/${sample}.hisat2.summary \
  --threads ${thread} \
  -x ${ref} \
  -1 $R1 \
  -2 $R2 \
  | samtools sort \
  -@ ${thread} \
  -o ${wkdir}/${sample}.hisat2.bam \
  - \
  1> ${wkdir}/${sample}.hisat2.log \
  2> ${wkdir}/${sample}.hisat2.err
