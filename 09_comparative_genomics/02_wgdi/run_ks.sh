#!/usr/bin/env bash
# Run WGDI -ks for all Tpra_X pairs in parallel (each is single-threaded).
# Waits for all to finish. Skips pairs that already have a non-empty .ks file.
set -uo pipefail
cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

WGDI=comparative_genomics/02_wgdi
pids=()
names=()

for X in Tpra Tboc Tstr Tfra Tocc TrepA TrepB; do
  pair="Tpra_${X}"
  ks="$WGDI/${pair}/${pair}.ks"
  if [[ -s "$ks" ]]; then
    echo "[skip] $pair: ${ks} already non-empty"
    continue
  fi
  echo "[start] $pair"
  (conda run -n wgdi wgdi -ks "$WGDI/${pair}/${pair}.ini" > "$WGDI/${pair}/ks.log" 2>&1 \
     && echo "[done] $pair $(wc -l < $ks 2>/dev/null) lines" \
     || echo "[fail] $pair") &
  pids+=($!)
  names+=("$pair")
done

# Report completion as each job ends
for i in "${!pids[@]}"; do
  wait "${pids[$i]}" || true
done
echo "[all-done]"
