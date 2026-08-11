#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.minimap2.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


# ref=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/data/ARS_RC_1.1.ref.fa
# ref_name=ARS_RC_1.1

ref=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/data/Milvus.ref.fa
ref_name=Milvus

sample=Hen17-A07
thread=28

minimap2 \
  -x asm20 \
  ${ref} \
  ${sample}.hic.hap1.p_ctg.fa \
  -t ${thread} \
  -o ${ref_name}.vs.${sample}.hap1.paf

minimap2 \
  -x asm20 \
  ${ref} \
  ${sample}.hic.hap2.p_ctg.fa \
  -t ${thread} \
  -o ${ref_name}.vs.${sample}.hap2.paf

ml GCC/13.2.0
ml R/4.4.1

paf2dotplot.r \
  ${ref_name}.vs.${sample}.hap1.paf \
  -o ${ref_name}.vs.${sample}.hap1

paf2dotplot.r \
  ${ref_name}.vs.${sample}.hap2.paf \
  -o ${ref_name}.vs.${sample}.hap2
