#!/bin/bash
# Emit MCScanX-style ctl files (4 lines: w, h, x-chrs, y-chrs) per WGDI pair.
# X-axis = second species, Y-axis = first species in the pair name.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
IN="${ROOT}/comparative_genomics/00_input"
OUT="${ROOT}/comparative_genomics/05_dotplots"
mkdir -p "$OUT"

chrs() { cut -f1 "${IN}/$1.lens" | paste -sd, -; }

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

for pair in "${!PAIRS[@]}"; do
  read sp1 sp2 <<<"${PAIRS[$pair]}"
  out="${OUT}/${pair}.ctl"
  {
    echo "1500"
    echo "1500"
    chrs "$sp2"
    chrs "$sp1"
  } > "$out"
  echo "wrote $out"
done
