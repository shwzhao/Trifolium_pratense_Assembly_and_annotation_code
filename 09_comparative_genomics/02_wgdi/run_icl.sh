#!/usr/bin/env bash
# Run WGDI -icl for each Tpra_X pair (skips ones already done).
set -euo pipefail
cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

for X in Tpra Tboc Tstr Tfra Tocc TrepA TrepB; do
  pair="Tpra_${X}"
  out="comparative_genomics/02_wgdi/${pair}/${pair}.collinearity"
  if [[ -s "$out" ]]; then
    blocks=$(grep -c "^# Alignment" "$out" || echo 0)
    echo "[skip] $pair already done ($blocks blocks)"
    continue
  fi
  echo "[run]  $pair"
  conda run -n wgdi wgdi -icl "comparative_genomics/02_wgdi/${pair}/${pair}.ini" > "comparative_genomics/02_wgdi/${pair}/icl.log" 2>&1
  blocks=$(grep -c "^# Alignment" "$out" || echo 0)
  echo "[done] $pair: $blocks blocks"
done
echo "[all-done] collinearity"
