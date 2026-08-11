#!/bin/bash
#SBATCH -A hpc2n2025-055
#SBATCH -C largemem
#SBATCH -c 5
#SBATCH -J run.juicebox.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

ml Java/23.0.2
# bash juicebox.sh
bash juicebox.review.v4.sh
