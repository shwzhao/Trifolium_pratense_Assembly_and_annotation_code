#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 20
#SBATCH -J run.hic_plot.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


# mock_agp_file.py Qingdao.genome.fa > Qingdao.genome.agp

haphic plot \
  Qingdao.genome.agp \
  HiC.filtered.bam \
  --prefix chr.500k. \
  --threads 20 \
  --specified_scaffolds chr1a,chr1b,chr2a,chr2b,chr3a,chr3b,chr4a,chr4b,chr5a,chr5b,chr6a,chr6b,chr7a,chr7b
