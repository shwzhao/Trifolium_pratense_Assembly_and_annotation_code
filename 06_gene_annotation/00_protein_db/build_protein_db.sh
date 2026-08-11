#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 16
#SBATCH -J run.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

# cat *pep.fa *protein.faa > pep.combined.fa

cd-hit -i pep.combined.fa -o pep.combined.cdhit.fa -c 0.95 -n 5 -T 16 -M 30000
