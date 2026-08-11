#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 40
#SBATCH -J run.edta.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

thread=30
# sed 's/SCAFFOLD_//;s/_unloc_1//' Trifolium_bocconei.hap1.fa > Trifolium_bocconei.hap1.renamed.fa 
genome=Trifolium_bocconei.hap1.renamed.fa

EDTA.pl \
  --genome ${genome} \
  --sensitive 1 \
  --anno 1 \
  --threads ${thread}
