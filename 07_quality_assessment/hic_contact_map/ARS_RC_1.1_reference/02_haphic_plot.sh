#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 20
#SBATCH -J run.haphic.plot.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


# haphic plot \
#   ARS_RC_1.1.ref.agp \
#   HiC.filtered.bam \
#   --threads 20

haphic plot \
  ARS_RC_1.1.ref.agp \
  HiC.filtered.bam \
  --threads 20 \
  --prefix chr.reorder. \
  --specified_scaffolds LG6,LG2,LG4,LG3,LG1,LG7,LG5
