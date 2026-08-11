#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.hifiasm.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense
thread=28

h1=${wkdir}/data/SRR18748592_1.qc.fastq
h2=${wkdir}/data/SRR18748592_2.qc.fastq
hifi_reads=${wkdir}/data/SRR18748591.fastq

hifiasm \
  -o Qingdao \
  --h1 ${h1} \
  --h2 ${h2}  \
  -t ${thread} \
  ${hifi_reads}
