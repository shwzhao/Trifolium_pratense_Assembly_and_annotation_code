#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J tdub_self
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

set -euo pipefail
# Suppress muscle core dumps (it segfaults on certain short/odd pairs;
# WGDI -ks tolerates this, so the dumps are pure clutter)
ulimit -c 0
module load GCC/13.3.0 DIAMOND/2.1.11

ROOT=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final
cd "$ROOT"

BLAST=comparative_genomics/01_blast
WGDI=comparative_genomics/02_wgdi/Tdub_Tdub
INI="$WGDI/Tdub_Tdub.ini"
THREADS=28

# 1. Tdub self-BLAST
if [[ ! -s "$BLAST/Tdub_vs_Tdub.blast" ]]; then
  diamond blastp \
    -q comparative_genomics/00_input/Tdub.pep.fa \
    -d "$BLAST/Tdub.dmnd" \
    -o "$BLAST/Tdub_vs_Tdub.blast" \
    --outfmt 6 --max-target-seqs 5 --evalue 1e-5 \
    --threads $THREADS --quiet
fi

# 2. Collinearity
conda run -n wgdi wgdi -icl "$INI" > "$WGDI/icl.log" 2>&1

# 3. Ks  (single-threaded; alignment+yn00 per pair)
conda run -n wgdi wgdi -ks "$INI" > "$WGDI/ks.log" 2>&1

# 4. Block info + Ks peaks + block-Ks dotplot
conda run -n wgdi wgdi -bi "$INI" > "$WGDI/bi.log" 2>&1
conda run -n wgdi wgdi -kp "$INI" > "$WGDI/kp.log" 2>&1
conda run -n wgdi wgdi -bk "$INI" > "$WGDI/bk.log" 2>&1

echo "[done]"
