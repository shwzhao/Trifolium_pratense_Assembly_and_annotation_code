#!/bin/bash
# Block-Ks dotplots for each WGDI pair using soi dotplot. OI-colored (cutoff 0.6),
# Ks histogram with jet colormap, median Ks per block, max Ks = 1.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
IN="${ROOT}/comparative_genomics/00_input"
WGDI="${ROOT}/comparative_genomics/02_wgdi"
OUT="${ROOT}/comparative_genomics/05_dotplots"
OF="${ROOT}/orthofinder_results/Results_Apr20_soi"

declare -A PAIRS=(
  [Tpra_Tpra]="Tpra Tpra"
  [Tpra_Tboc]="Tpra Tboc"
  [Tpra_Tstr]="Tpra Tstr"
  [Tpra_Tfra]="Tpra Tfra"
  [Tpra_Tocc]="Tpra Tocc"
  [Tpra_TrepA]="Tpra TrepA"
  [Tpra_TrepB]="Tpra TrepB"
  [Tpra_Tsub]="Tpra Tsub"
  [Tpra_Tdub]="Tpra Tdub"
  [Tpra_Medi]="Tpra Medi"
  [Tboc_Tstr]="Tboc Tstr"
  [Tfra_Tocc]="Tfra Tocc"
)

cd "$OUT"
for pair in "${!PAIRS[@]}"; do
  read sp1 sp2 <<<"${PAIRS[$pair]}"
  col="${WGDI}/${pair}/${pair}.collinearity"
  ks="${WGDI}/${pair}/${pair}.ks"
  ctl="${OUT}/${pair}.ctl"
  log="${OUT}/${pair}.soi.dotplot.log"
  if [[ ! -s "$col" || ! -s "$ks" || ! -s "$ctl" ]]; then
    echo "SKIP $pair"
    continue
  fi
  echo "==> $pair"
  conda run -n OrthoIndex soi dotplot \
    -s "$col" \
    -g "${IN}/${sp1}.gff" "${IN}/${sp2}.gff" \
    -c "$ctl" \
    -o "${pair}.soi" \
    --kaks "$ks" \
    --ks-hist --max-ks 1 --ks-cmap jet --use-median \
    --ofdir "$OF" \
    --of-ratio 0.6 --of-color \
    --format pdf > "$log" 2>&1 || {
      echo "FAILED $pair"; tail -10 "$log"
    }
done
