#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.rmre.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

db=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/data/ref_ptmt
thread=28

blastn \
  -query quarTeT.NOchr.filled.fasta \
  -db ${db} \
  -outfmt 6 \
  -out "Q_contigs.blastn.R_ref_ptmt.tsv" \
  -num_threads ${thread}

awk '{if($3>85)print}' Q_contigs.blastn.R_ref_ptmt.tsv \
  | cut -f 1 \
  | sort -u \
  > contigs.from_ptmt.txt

# 去除染色体来源 contigs
minimap2 \
  quarTeT.chr.filled.fasta \
  quarTeT.NOchr.filled.fasta \
  -t ${thread} \
  --secondary=no \
  > Q_contigs.minimap2.R_chr.paf

awk 'BEGIN{OFS="\t"}{coverage=($4-$3)/$2*100; identity=$10/$11*100; print $1,$2,coverage,identity}' Q_contigs.minimap2.R_chr.paf \
  | awk '{if($3>90 && $4>95)print $1}' \
  | sort -u \
  > contigs.from_chr.txt
