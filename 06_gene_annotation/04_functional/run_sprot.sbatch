#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J tpra_sprot
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=4:00:00

set -euo pipefail
ulimit -c 0
module load GCC/13.3.0 DIAMOND/2.1.11

ROOT=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final
cd "$ROOT"

DB=functional_annotation/db/sprot
IN=functional_annotation/input
OUT=functional_annotation/output_blast
THREADS=28

# 1. Download Swiss-Prot (small, ~90 MB compressed)
if [[ ! -s "$DB/uniprot_sprot.fasta.gz" ]]; then
  wget -q -O "$DB/uniprot_sprot.fasta.gz" \
    https://ftp.uniprot.org/pub/databases/uniprot/current_release/knowledgebase/complete/uniprot_sprot.fasta.gz
  echo "[wget] swiss-prot $(ls -lh $DB/uniprot_sprot.fasta.gz | awk '{print $5}')"
fi

# 2. makedb
if [[ ! -s "$DB/sprot.dmnd" ]]; then
  diamond makedb --in "$DB/uniprot_sprot.fasta.gz" -d "$DB/sprot" --threads $THREADS --quiet
fi

# 3. BLASTP each haplotype
for acc in HEN17-A07_R.hap1 HEN17-A07_R.hap2 Emerson_R.hap1 Emerson_R.hap2; do
  out="$OUT/${acc}.sprot.blast"
  [[ -s "$out" ]] && { echo "[skip] $out"; continue; }
  diamond blastp \
    -q "$IN/${acc}.all.pep.fa" \
    -d "$DB/sprot.dmnd" \
    -o "$out" \
    --outfmt 6 --max-target-seqs 5 --evalue 1e-5 \
    --threads $THREADS --quiet
  echo "[done] $out  ($(wc -l < $out) hits)"
done
