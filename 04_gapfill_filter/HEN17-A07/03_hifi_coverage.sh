#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.coverage.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Hen17-A07

sample=Hen17-A07
thread=28

hifi_fq=${wkdir}/../data/SRR15433789.fastq

minimap2 \
  -ax map-hifi \
  -N 1 \
  --secondary=no \
  ${sample}.rm_re.fa \
  ${hifi_fq} \
  -t ${thread} \
  | samtools view -b -@ ${thread} -F 2304 - \
  | samtools sort -@ ${thread} -O BAM -m 3G -o aln.bam

samtools index aln.bam -@ ${thread}
samtools coverage aln.bam > aln.bam.coverage

