#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.haphic.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense

# sample=Hen17-A07
# cd ${wkdir}/${sample}

# h1=${wkdir}/data/SRR18748592_1.qc.fastq
# h2=${wkdir}/data/SRR18748592_2.qc.fastq

h1=${wkdir}/data/Hen17-A07.hic.1.fq
h2=${wkdir}/data/Hen17-A07.hic.2.fq

# ml GCCcore/13.2.0
# ml BWA/0.7.18

ml GCC/14.2.0
ml SAMtools/1.22

thread=28

export PATH=$PATH:/proj/nobackup/hpc2nstor2024-021/shwzhao/bin/software/HapHiC/utils/

# Align Hi-C data to the assembly, remove PCR duplicates and filter out secondary and supplementary alignments
# bwa index ${sample}.hic.hap.p_ctg.fa
asm=ARS_RC_1.1.ref.fa
bwa index ${asm}

bwa mem -5SP -t ${thread} ${asm} \
  ${h1} \
  ${h2} \
  | samblaster \
  | samtools view - -@ ${thread} -S -h -b -F 3340 -o HiC.bam

# Filter the alignments with MAPQ 1 (mapping quality ≥ 1) and NM 3 (edit distance < 3)
# filter_bam is in the directory of HapHiC downloaded
filter_bam HiC.bam 1 --nm 3 --threads ${thread} \
  | samtools view - -b -@ ${thread} -o HiC.filtered.bam


# haphic pipeline \
#   ${sample}.hic.hap.p_ctg.fa \
#   HiC.filtered.bam \
#   14 \
#   --gfa "${sample}.hic.hap1.p_ctg.gfa,${sample}.hic.hap2.p_ctg.gfa" \
#   --phasing_weight 0

