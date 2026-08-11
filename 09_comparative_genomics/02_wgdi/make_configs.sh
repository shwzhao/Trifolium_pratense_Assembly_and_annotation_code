#!/usr/bin/env bash
# Generate a single Tpra_{X}.ini per comparison containing all WGDI sections.
set -euo pipefail
cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

IN=comparative_genomics/00_input
BLAST=comparative_genomics/01_blast
WGDI=comparative_genomics/02_wgdi

for X in Tpra Tboc Tstr Tfra Tocc TrepA TrepB; do
  pair="Tpra_${X}"
  dir="$WGDI/$pair"
  mkdir -p "$dir"
  conf="$dir/${pair}.ini"

  # Blast: use Tpra_vs_X direction (query Tpra, target X). For self, Tpra_vs_Tpra.
  blast="$BLAST/Tpra_vs_${X}.blast"

  cat > "$conf" <<EOF
[dotplot]
blast = $blast
gff1 = $IN/Tpra.gff
gff2 = $IN/${X}.gff
lens1 = $IN/Tpra.lens
lens2 = $IN/${X}.lens
genome1_name = Tpra
genome2_name = ${X}
multiple = 1
score = 100
evalue = 1e-5
repeat_number = 10
position = order
blast_reverse = false
ancestor_left = none
ancestor_top = none
markersize = 0.5
figsize = 10,10
savefig = $dir/${pair}.dotplot.pdf

[collinearity]
gff1 = $IN/Tpra.gff
gff2 = $IN/${X}.gff
lens1 = $IN/Tpra.lens
lens2 = $IN/${X}.lens
blast = $blast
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
savefile = $dir/${pair}.collinearity

[ks]
cds_file = $IN/all.cds.fa
pep_file = $IN/all.pep.fa
align_software = muscle
pairs_file = $dir/${pair}.collinearity
ks_file = $dir/${pair}.ks

[blockinfo]
blast = $blast
gff1 = $IN/Tpra.gff
gff2 = $IN/${X}.gff
lens1 = $IN/Tpra.lens
lens2 = $IN/${X}.lens
collinearity = $dir/${pair}.collinearity
score = 100
evalue = 1e-5
repeat_number = 20
position = order
ks = $dir/${pair}.ks
ks_col = ks_NG86
savefile = $dir/${pair}.blockinfo.csv

[blockks]
lens1 = $IN/Tpra.lens
lens2 = $IN/${X}.lens
genome1_name = Tpra
genome2_name = ${X}
blockinfo = $dir/${pair}.blockinfo.csv
pvalue = 0.2
tandem = true
tandem_length = 200
markersize = 1
area = 0,2
block_length = 5
figsize = 8,8
savefig = $dir/${pair}.blockks.pdf
EOF
  echo "wrote $conf"
done
