#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.orthofinder.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

set -euo pipefail
cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

# Drop any stale orthofinder output so orthofinder doesn't error on pre-existing Results_*
IN=orthofinder_input
OUT=orthofinder_results
rm -rf "$OUT"

conda run -n orthofinder3 orthofinder \
  -f "$IN" \
  -o "$OUT" \
  -M msa \
  -S diamond \
  -A famsa \
  -T fasttree \
  -t 28 -a 28 \
  -n trifolium

echo "[done] OrthoFinder finished"
