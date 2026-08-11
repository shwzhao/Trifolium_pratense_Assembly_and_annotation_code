#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.hic_bwa.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


# cat ../../Analysis_minimap/oriented/Qingdao.?.fa Qingdao.scaffold.fa > Qingdao.genome.fa

wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense

# h1=${wkdir}/data/Hen17-A07.hic.1.fq
# h2=${wkdir}/data/Hen17-A07.hic.2.fq

h1=${wkdir}/data/SRR18748592_1.qc.fastq
h2=${wkdir}/data/SRR18748592_2.qc.fastq

ml GCCcore/13.2.0
ml BWA/0.7.18

# ml GCC/14.2.0
# ml SAMtools/1.22

thread=28

export PATH=$PATH:/proj/nobackup/hpc2nstor2024-021/shwzhao/bin/software/HapHiC/utils/

asm=Qingdao.genome.fa
bwa index ${asm}

bwa mem -5SP -t ${thread} ${asm} \
  ${h1} \
  ${h2} \
  | samblaster \
  | samtools view - -@ ${thread} -S -h -b -F 3340 -o HiC.bam

filter_bam HiC.bam 1 --nm 3 --threads ${thread} \
  | samtools view - -b -@ ${thread} -o HiC.filtered.bam


