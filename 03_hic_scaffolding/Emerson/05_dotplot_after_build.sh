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
# ref=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Hen17-A07/04.build/out_JBAT.review.v4.FINAL.fa
ref=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Hen17-A07/04.build/out_JBAT.review.v4.FINAL.chra.fa
ref_name=Hen17-A07.a

asm=out_JBAT.review.v1.FINAL.fa

sample=Qingdao
thread=20

minimap2 \
  -x asm20 \
  ${ref} \
  ${asm} \
  -t ${thread} \
  -o ${ref_name}.vs.${sample}.paf

ml GCC/13.2.0
ml R/4.4.1

paf2dotplot.r \
  ${ref_name}.vs.${sample}.paf \
  -o ${ref_name}.vs.${sample}
