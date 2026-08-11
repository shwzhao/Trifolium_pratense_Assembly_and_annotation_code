#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.lifton.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


asm=Trifolium_bocconei.genome.fa
asm_gff=Trifolium_bocconei.lifton.by_Trfra.gff

ref=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Trifolium_fragiferum/Trifolium_fragiferum.genome.fa
# gff=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Trifolium_fragiferum/Trifolium_fragiferum.gff
# awk '{if($3=="mRNA")print $9}' $gff | sed 's/ID=//;s/;/\n/;s/Parent=//g;s/;.*//g' | grep -Ff - $gff > Trfra.lifton.gff
ref_gff=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Trifolium_bocconei/Trfra.lifton.gff

thread=28

lifton \
  -g ${ref_gff} \
  -o ${asm_gff} \
  -copies \
  -sc 0.95 \
  ${asm} \
  ${ref} \
  -t ${thread}

