#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J eggnog_Tpra
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=1-00:00:00

set -euo pipefail
ulimit -c 0

ROOT=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final
cd "$ROOT"

EGG_DATA=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-021/shwzhao/bin/software/eggnog-mapper/data
IN=functional_annotation/input
OUT=functional_annotation/output
mkdir -p "$OUT"

THREADS=28

for acc in HEN17-A07_R.hap1 HEN17-A07_R.hap2 Emerson_R.hap1 Emerson_R.hap2; do
  PEP="${IN}/${acc}.all.pep.fa"
  DONE="${OUT}/${acc}.emapper.annotations"
  if [[ -s "$DONE" ]]; then
    echo "[skip] ${acc} (${DONE} exists)"
    continue
  fi
  echo "[run ] ${acc}  (proteins: $(grep -c '^>' "$PEP"))"
  conda run -n eggnog emapper.py \
    -i "$PEP" \
    --itype proteins \
    --output "${acc}" \
    --output_dir "$OUT" \
    --data_dir "$EGG_DATA" \
    --cpu $THREADS \
    --dbmem \
    --override
done

echo "[done] EggNOG annotations written to $OUT"
