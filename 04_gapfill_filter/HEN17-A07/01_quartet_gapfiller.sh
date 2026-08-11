#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.quartet.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Hen17-A07
thread=28

ref=${wkdir}/04.build/out_JBAT.review.v4.FINAL.rename.fa

# mkdir ${wkdir}/05.gapfilling
# cd ${wkdir}/05.gapfilling

contigs=contigs.fa
hifi_fa=${wkdir}/../data/SRR15433789.fasta

quartet.py GapFiller \
  -d ${ref} \
  -g ${contigs} ${hifi_fa} \
  -t ${thread}

