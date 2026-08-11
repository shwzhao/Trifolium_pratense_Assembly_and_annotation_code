#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J tpra_new_pairs
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=1-00:00:00

# BLAST + WGDI -icl for the 7 species-tree adjacent pairs missing from the
# earlier runs. Skip Ks (SOI filter uses orthology, not Ks).
set -euo pipefail
module load GCC/13.3.0 DIAMOND/2.1.11

ROOT=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final
cd "$ROOT"
IN=comparative_genomics/00_input
BLAST=comparative_genomics/01_blast
WGDI=comparative_genomics/02_wgdi
THREADS=28
OPTS="--outfmt 6 --max-target-seqs 5 --evalue 1e-5 --threads $THREADS --quiet"

blast_pair() {
  local q=$1 t=$2
  local out="$BLAST/${q}_vs_${t}.blast"
  if [[ -s "$out" ]]; then
    echo "[skip] $out"
    return
  fi
  echo "[blast] $out"
  diamond blastp -q "$IN/${q}.pep.fa" -d "$BLAST/${t}.dmnd" -o "$out" $OPTS
}

PAIRS=(
  "Medi Tdub"
  "Tdub Tocc"
  "Tocc TrepA"
  "TrepA TrepB"
  "TrepB Tfra"
  "Tfra Tsub"
  "Tsub Tboc"
)

# 1. BLAST both directions
for pp in "${PAIRS[@]}"; do
  read sp1 sp2 <<<"$pp"
  blast_pair "$sp1" "$sp2"
  blast_pair "$sp2" "$sp1"
done

# 2. WGDI -icl collinearity (single-threaded, but pairs run concurrently)
for pp in "${PAIRS[@]}"; do
  read sp1 sp2 <<<"$pp"
  pair="${sp1}_${sp2}"
  out="$WGDI/$pair/$pair.collinearity"
  if [[ -s "$out" ]]; then
    echo "[skip icl] $out"
    continue
  fi
  echo "[icl]   $pair"
  conda run -n wgdi wgdi -icl "$WGDI/$pair/$pair.ini" \
    > "$WGDI/$pair/icl.log" 2>&1 &
done
wait
echo "[done] all new pairs"
