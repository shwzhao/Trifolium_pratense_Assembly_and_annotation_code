#!/usr/bin/env bash
# Make a ks<=0.4 filtered blockinfo.csv per pair, then re-run `wgdi -bk`
# to produce a block-Ks dotplot of the filtered (orthologous) blocks only.
set -euo pipefail
cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

WGDI=comparative_genomics/02_wgdi
IN=comparative_genomics/00_input

filter_csv() {
  local src=$1 dst=$2
  python3 - "$src" "$dst" <<'PY'
import csv, sys
src, dst = sys.argv[1], sys.argv[2]
with open(src) as fh, open(dst, "w", newline="") as fo:
    rd = csv.DictReader(fh)
    wr = csv.DictWriter(fo, fieldnames=rd.fieldnames)
    wr.writeheader()
    kept = 0
    for r in rd:
        try:
            ks = float(r.get("ks_median", ""))
        except ValueError:
            continue
        if 0 < ks <= 0.4:
            wr.writerow(r); kept += 1
    print(f"  kept {kept} blocks in {dst}")
PY
}

write_bk_ini() {
  local sp1=$1 sp2=$2 pair="${sp1}_${sp2}" dir="$WGDI/$pair"
  local conf="$dir/${pair}.bk_ks04.ini"
  cat > "$conf" <<EOF
[blockks]
lens1 = $IN/${sp1}.lens
lens2 = $IN/${sp2}.lens
genome1_name = ${sp1}
genome2_name = ${sp2}
blockinfo = $dir/${pair}.blockinfo.ks04.csv
pvalue = 0.2
tandem = true
tandem_length = 200
markersize = 1
area = 0,0.4
block_length = 5
figsize = 8,8
savefig = $dir/${pair}.blockks.ks04.pdf
EOF
  echo "$conf"
}

for pair_spec in "Tpra:Tpra" "Tpra:Tboc" "Tpra:Tstr" "Tpra:Tfra" "Tpra:Tocc" "Tpra:TrepA" "Tpra:TrepB" "Tboc:Tstr" "Tfra:Tocc"; do
  sp1=${pair_spec%:*}; sp2=${pair_spec#*:}
  pair="${sp1}_${sp2}"
  dir="$WGDI/$pair"
  src="$dir/${pair}.blockinfo.csv"
  dst="$dir/${pair}.blockinfo.ks04.csv"
  if [[ ! -s "$src" ]]; then
    echo "[skip] $pair: missing $src"
    continue
  fi
  echo "[filter] $pair"
  filter_csv "$src" "$dst"
  conf=$(write_bk_ini "$sp1" "$sp2")
  conda run -n wgdi wgdi -bk "$conf" > "$dir/bk_ks04.log" 2>&1 && \
    echo "  -> $dir/${pair}.blockks.ks04.pdf" || \
    { echo "  FAIL"; tail -5 "$dir/bk_ks04.log"; }
done
echo "[all-done]"
