#!/usr/bin/env bash
# Run pairwise DIAMOND BLASTP: each non-Tpra species vs Tpra in both directions, plus Tpra self.
set -euo pipefail
module load GCC/13.3.0 DIAMOND/2.1.11

cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

IN=comparative_genomics/00_input
DB=comparative_genomics/01_blast
THREADS=10
OPTS="--outfmt 6 --max-target-seqs 5 --evalue 1e-5 --threads $THREADS --quiet"

run_pair() {
  local q=$1 t=$2
  local out="$DB/${q}_vs_${t}.blast"
  if [[ -s "$out" ]]; then
    echo "[skip] $out exists"
    return
  fi
  echo "[run]  ${q}_vs_${t}"
  diamond blastp -q "$IN/${q}.pep.fa" -d "$DB/${t}.dmnd" -o "$out" $OPTS
}

# Tpra self
run_pair Tpra Tpra

for sp in Tboc Tstr Tfra Tocc TrepA TrepB; do
  run_pair Tpra  "$sp"
  run_pair "$sp" Tpra
done

echo "[done] all BLASTP runs"
