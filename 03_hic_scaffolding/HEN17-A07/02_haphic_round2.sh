#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 10
#SBATCH -J run.haphic2.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


wkdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense

sample=Hen17-A07

cd ${wkdir}/${sample}

# conda activate haphic

# scaffolding using haphic and results of hifiasm
haphic pipeline \
  ${sample}.hic.hap.p_ctg.fa \
  HiC.filtered.bam \
  14 \
  --gfa "${sample}.hic.hap1.p_ctg.gfa,${sample}.hic.hap2.p_ctg.gfa" \
  --phasing_weight 0

