#!/bin/bash
# SOI's parse_gff collapses gene entries by (species, chrom) but derives species
# from `gene|id` prefixes; with bare gene IDs, every gene is species=None so
# matching chrom names from two GFFs collide. Work around by writing per-pair
# GFFs with chroms prefixed by species abbrev, a matching ctl, and a renamed
# collinearity file, then rerunning soi dotplot.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
IN="${ROOT}/comparative_genomics/00_input"
WGDI="${ROOT}/comparative_genomics/02_wgdi"
OUT="${ROOT}/comparative_genomics/05_dotplots"
OF="${ROOT}/orthofinder_results/Results_Apr20_soi"
TMP="${OUT}/_prefixed"
mkdir -p "$TMP"

run_pair() {
  local pair=$1 sp1=$2 sp2=$3
  local g1="${TMP}/${pair}.${sp1}.gff" g2="${TMP}/${pair}.${sp2}.gff"
  local col="${TMP}/${pair}.collinearity"
  local ctl="${TMP}/${pair}.ctl"

  # Prefix chromosome column (col 1) in each GFF
  awk -v p="${sp1}_" 'BEGIN{OFS="\t"}{$1=p$1; print}' \
      "${IN}/${sp1}.gff" > "$g1"
  awk -v p="${sp2}_" 'BEGIN{OFS="\t"}{$1=p$1; print}' \
      "${IN}/${sp2}.gff" > "$g2"

  # Rewrite chrom names in .collinearity header lines (format:
  #   # Alignment N: score=... N=K chrA&chrB plus)
  # First sp1 chroms occur left of '&', sp2 chroms right.
  awk -v p1="${sp1}_" -v p2="${sp2}_" '
    /^#/ {
      n = split($0, parts, " ")
      for (i = 1; i <= n; i++) {
        if (index(parts[i], "&") > 0) {
          split(parts[i], two, "&")
          parts[i] = p1 two[1] "&" p2 two[2]
        }
      }
      out = parts[1]
      for (i = 2; i <= n; i++) out = out " " parts[i]
      print out; next
    }
    { print }
  ' "${WGDI}/${pair}/${pair}.collinearity" > "$col"

  # ctl: prefixed sp2 chroms on x (line 3), prefixed sp1 chroms on y (line 4)
  {
    echo "1500"; echo "1500"
    awk -v p="${sp2}_" '{print p$1}' "${IN}/${sp2}.lens" | paste -sd, -
    awk -v p="${sp1}_" '{print p$1}' "${IN}/${sp1}.lens" | paste -sd, -
  } > "$ctl"

  echo "==> ${pair}"
  conda run -n OrthoIndex soi dotplot \
    -s "$col" \
    -g "$g1" "$g2" \
    -c "$ctl" \
    -o "${OUT}/${pair}.soi" \
    --kaks "${WGDI}/${pair}/${pair}.ks" \
    --ks-hist --max-ks 1 --ks-cmap jet --use-median \
    --ofdir "$OF" \
    --of-ratio 0.6 --of-color \
    --format pdf > "${OUT}/${pair}.soi.dotplot.log" 2>&1
}

run_pair Tpra_Medi Tpra Medi
run_pair Tfra_Tocc Tfra Tocc
run_pair Tboc_Tstr Tboc Tstr
