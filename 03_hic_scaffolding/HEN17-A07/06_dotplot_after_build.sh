#!/bin/bash
#SBATCH -A hpc2n2025-055
#SBATCH -C largemem
#SBATCH -c 20
#SBATCH -J run.minimap2.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


# ref=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/data/Milvus.ref.fa
# ref_name=Milvus

ref=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/data/Trpr.ref.fa
ref_name=Trpr

sample=Hen17-A07
thread=20

# sam=scaffolds.fa
version=review.v3
asm=out_JBAT.${version}.FINAL.fa

minimap2 \
  -x asm20 \
  ${ref} \
  ${asm} \
  -t ${thread} \
  -o ${ref_name}.vs.${sample}.scaffolds.${version}.paf

ml GCC/13.2.0
ml R/4.4.1

paf2dotplot.r \
  ${ref_name}.vs.${sample}.scaffolds.${version}.paf \
  -o ${ref_name}.vs.${sample}.scaffolds.${version}


