#!/bin/bash
# Emit WGDI ini files (collinearity-only section) for the 7 species-tree
# adjacent pairs that weren't run before.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
IN="${ROOT}/comparative_genomics/00_input"
BLAST="${ROOT}/comparative_genomics/01_blast"
WGDI="${ROOT}/comparative_genomics/02_wgdi"

make_ini() {
  local sp1=$1 sp2=$2
  local pair="${sp1}_${sp2}"
  local dir="${WGDI}/${pair}"
  mkdir -p "$dir"
  cat > "${dir}/${pair}.ini" <<EOF
[collinearity]
gff1 = ${IN}/${sp1}.gff
gff2 = ${IN}/${sp2}.gff
lens1 = ${IN}/${sp1}.lens
lens2 = ${IN}/${sp2}.lens
blast = ${BLAST}/${sp1}_vs_${sp2}.blast
blast_reverse = false
comparison = genomes
multiple = 1
process = 10
evalue = 1e-5
score = 100
grading = 50,30,25
mg = 25,25
pvalue = 1
repeat_number = 20
positon = order
savefile = ${dir}/${pair}.collinearity
EOF
}

make_ini Medi Tdub
make_ini Tdub Tocc
make_ini Tocc TrepA
make_ini TrepA TrepB
make_ini TrepB Tfra
make_ini Tfra Tsub
make_ini Tsub Tboc
echo "wrote 7 ini files"
