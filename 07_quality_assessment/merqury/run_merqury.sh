#!/bin/bash
#SBATCH -A hpc2n2026-157
# #SBATCH -C largemem
#SBATCH -c 3
#SBATCH -J run.merqury.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense


hifi_reads=${wkdir}/data/SRR15433789.fastq # HEN
sample=HEN17-A07_R

k=21

meryl \
  k=$k count \
  ${hifi_reads} \
  output \
  ${sample}.hifi.meryl

merqury.sh \
  ${sample}.hifi.meryl \
  ../HEN17-A07_R.hap1.genome.fa \
  ../HEN17-A07_R.hap2.genome.fa \
  ${sample}


################################################
hifi_reads=${wkdir}/data/SRR18748591.fastq # EMR
sample=Emerson_R

meryl \
  k=$k count \
  ${hifi_reads} \
  output \
  ${sample}.hifi.meryl


merqury.sh \
  ${sample}.hifi.meryl \
  ../Emerson_R.hap1.genome.fa \
  ../Emerson_R.hap2.genome.fa \
  ${sample}


