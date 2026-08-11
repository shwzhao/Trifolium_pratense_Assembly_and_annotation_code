#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 40
#SBATCH -J run.edta.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

thread=30

for genome in `echo ../Emerson_R.genome.fa ../HEN17-A07_R.genome.fa`
do
EDTA.pl \
  --genome ${genome} \
  --sensitive 1 \
  --anno 1 \
  --threads ${thread}
done
