#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.pmat.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense
hifi_reads=${wkdir}/data/SRR15433789.fastq
thread=28

PMAT autoMito \
  -i ${hifi_reads} \
  -o . \
  -st hifi \
  -g 420m \
  -m \
  -tp all \
  -cpu ${thread} \
  -fc 2

