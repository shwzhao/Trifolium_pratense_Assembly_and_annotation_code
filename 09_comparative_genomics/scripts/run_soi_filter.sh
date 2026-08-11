#!/bin/bash
# Filter WGDI collinearity files through SOI (Orthology Index) using the
# OrthoFinder3→2 reshaped results dir. Outputs per-pair filtered collinearity
# and log into 03_orthologs/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OF_DIR="${ROOT}/orthofinder_results/Results_Apr20_soi"
WGDI_DIR="${ROOT}/comparative_genomics/02_wgdi"
OUT_DIR="${ROOT}/comparative_genomics/03_orthologs"
OI_CUTOFF="${OI_CUTOFF:-0.6}"
MIN_N="${MIN_N:-5}"

mkdir -p "$OUT_DIR"

PAIRS=(
  Tpra_Tpra Tpra_Tboc Tpra_Tstr Tpra_Tfra Tpra_Tocc
  Tpra_TrepA Tpra_TrepB Tpra_Tsub Tpra_Tdub Tpra_Medi
  Tboc_Tstr Tfra_Tocc
)

for pair in "${PAIRS[@]}"; do
  col="${WGDI_DIR}/${pair}/${pair}.collinearity"
  out="${OUT_DIR}/${pair}.soi.collinearity"
  log="${OUT_DIR}/${pair}.soi.log"
  if [[ ! -s "$col" ]]; then
    echo "SKIP ${pair}: $col missing"
    continue
  fi
  echo "==> ${pair}"
  conda run -n OrthoIndex soi filter \
    -s "$col" \
    -o "$OF_DIR" \
    -c "$OI_CUTOFF" -n "$MIN_N" \
    > "$out" 2> "$log" || {
      echo "FAILED ${pair} (see ${log})"
      continue
    }
  grep "^# Alignment" -c "$out" | xargs -I{} echo "    retained {} blocks"
done
