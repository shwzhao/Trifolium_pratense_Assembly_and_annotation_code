#!/bin/bash
#SBATCH -A hpc2n2026-157
# #SBATCH -C largemem
#SBATCH -c 10
#SBATCH -J run.jellyfish.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense
thread=10

hifi_reads=${wkdir}/data/SRR15433789.fastq # HEN
sample=HEN17-A07_R

# hifi_reads=${wkdir}/data/SRR18748591.fastq # EMR
# sample=Emerson_R

jellyfish count \
  -C \
  -m 31 \
  -t ${thread} \
  -o ${sample}_31mer \
  -s 5G \
  ${hifi_reads}

jellyfish histo \
  ${sample}_31mer \
  -t ${thread} \
  -o ${sample}_31mer.histo

hifi_reads=${wkdir}/data/SRR18748591.fastq # EMR
sample=Emerson_R

jellyfish count \
  -C \
  -m 31 \
  -t ${thread} \
  -o ${sample}_31mer \
  -s 5G \
  ${hifi_reads}

jellyfish histo \
  ${sample}_31mer \
  -t ${thread} \
  -o ${sample}_31mer.histo
