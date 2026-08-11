#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.qc.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense
thread=28

mkdir ${wkdir}/Hen17-A07
cd ${wkdir}/Hen17-A07

h1=${wkdir}/data/Hen17-A07.hic.1.fq
h2=${wkdir}/data/Hen17-A07.hic.2.fq
hifi_reads=${wkdir}/data/SRR15433789.fastq
ont_reads=${wkdir}/data/SRR15433793.fastq

hifiasm \
  -o Hen17-A07 \
  --h1 ${h1} \
  --h2 ${h2}  \
  --ul ${ont_reads} \
  -t 40 \
  ${hifi_reads}
