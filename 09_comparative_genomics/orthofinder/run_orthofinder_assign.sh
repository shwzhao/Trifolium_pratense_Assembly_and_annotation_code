#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.orthofinder_assign.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=1-00:00:00

set -euo pipefail
cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

conda run -n orthofinder3 orthofinder \
  --assign orthofinder_assign_input \
  --core orthofinder_results/Results_trifolium \
  -M msa \
  -S diamond \
  -A famsa \
  -T fasttree \
  -t 28 -a 28

echo "[done] OrthoFinder --assign finished"
