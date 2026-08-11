#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J tpra_nr
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=2-00:00:00

# NR BLASTP pipeline: download (~230 GB), makedb (~4-6 h), BLASTP x4 haplotypes
# (~2-3 h each). Total wall time ≈ 16-22 h.
set -euo pipefail
ulimit -c 0
module load GCC/13.3.0 DIAMOND/2.1.11

ROOT=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final
cd "$ROOT"

DB=functional_annotation/db/nr
IN=functional_annotation/input
OUT=functional_annotation/output_blast
THREADS=28

# 1. Download NR (FTP, resume-capable)
if [[ ! -s "$DB/nr.gz" ]]; then
  echo "[wget] downloading NR (large; resumable)"
  wget -c -q -O "$DB/nr.gz" \
    https://ftp.ncbi.nlm.nih.gov/blast/db/FASTA/nr.gz
  echo "[wget] done  $(ls -lh $DB/nr.gz | awk '{print $5}')"
fi

# 2. makedb (DIAMOND reads gz directly)
if [[ ! -s "$DB/nr.dmnd" ]]; then
  diamond makedb --in "$DB/nr.gz" -d "$DB/nr" --threads $THREADS --quiet
  echo "[makedb] $(ls -lh $DB/nr.dmnd | awk '{print $5}')"
fi

# 3. BLASTP each haplotype (short --max-target-seqs to bound output size)
for acc in HEN17-A07_R.hap1 HEN17-A07_R.hap2 Emerson_R.hap1 Emerson_R.hap2; do
  out="$OUT/${acc}.nr.blast"
  [[ -s "$out" ]] && { echo "[skip] $out"; continue; }
  diamond blastp \
    -q "$IN/${acc}.all.pep.fa" \
    -d "$DB/nr.dmnd" \
    -o "$out" \
    --outfmt 6 --max-target-seqs 1 --evalue 1e-5 \
    --threads $THREADS --quiet
  echo "[done] $out  ($(wc -l < $out) hits)"
done
