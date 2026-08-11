#!/usr/bin/env bash
# Append [kspeaks] and [peaksfit] sections to each pair's .ini
set -euo pipefail
cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

WGDI=comparative_genomics/02_wgdi

for X in Tpra Tboc Tstr Tfra Tocc TrepA TrepB; do
  pair="Tpra_${X}"
  conf="$WGDI/${pair}/${pair}.ini"
  dir="$WGDI/${pair}"

  # Skip if already appended
  if grep -q "^\[kspeaks\]" "$conf"; then
    echo "[skip] $pair sections already present"
    continue
  fi

  cat >> "$conf" <<EOF

[kspeaks]
blockinfo = $dir/${pair}.blockinfo.csv
pvalue = 0.2
tandem = true
block_length = 5
ks_area = 0,10
multiple = 1
homo = -1,1
fontsize = 9
area = 0,3
figsize = 10,6.18
savefig = $dir/${pair}.kspeaks.pdf
savefile = $dir/${pair}.kspeaks.csv

[peaksfit]
blockinfo = $dir/${pair}.kspeaks.csv
mode = median
bins_number = 200
ks_area = 0,10
fontsize = 9
area = 0,3
figsize = 10,6.18
shadow = true
savefig = $dir/${pair}.peaksfit.pdf
EOF
  echo "[ok] $pair sections appended"
done
