#!/bin/bash
#SBATCH -A hpc2n2026-157
# #SBATCH -C largemem
#SBATCH -c 3
#SBATCH -J run.merqury.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00



quartet.py TeloExplorer \
  -i HEN17-A07_R.genome.fa \
  -c plant \
  -p HEN17-A07_R \
  --noplot


quartet.py TeloExplorer \
  -i Emerson_R.genome.fa \
  -c plant \
  -p Emerson_R \
  --noplot
