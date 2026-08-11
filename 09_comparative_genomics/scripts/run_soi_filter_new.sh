#!/bin/bash
# Run soi filter on the 7 new WGDI collinearity files produced by run_new_pairs.sbatch.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OF="${ROOT}/orthofinder_results/Results_Apr20_soi"
WGDI="${ROOT}/comparative_genomics/02_wgdi"
OUT="${ROOT}/comparative_genomics/03_orthologs"
OI="${OI_CUTOFF:-0.6}"
N="${MIN_N:-5}"

mkdir -p "$OUT"
PAIRS=( Medi_Tdub Tdub_Tocc Tocc_TrepA TrepA_TrepB TrepB_Tfra Tfra_Tsub Tsub_Tboc )

for pair in "${PAIRS[@]}"; do
  col="${WGDI}/${pair}/${pair}.collinearity"
  if [[ ! -s "$col" ]]; then
    echo "SKIP $pair: $col missing/empty"
    continue
  fi
  echo "==> $pair"
  conda run -n OrthoIndex soi filter \
    -s "$col" -o "$OF" -c "$OI" -n "$N" \
    > "${OUT}/${pair}.soi.collinearity" \
    2> "${OUT}/${pair}.soi.log"
  retained=$(grep -c "^# Alignment" "${OUT}/${pair}.soi.collinearity" || true)
  echo "    retained ${retained} blocks"
done
