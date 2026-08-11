#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J ips_%x
#SBATCH --output=ips_%j.out
#SBATCH --error=ips_%j.err
#SBATCH --time=2-00:00:00

# One haplotype per job. Haplotype passed via $ACC (set by submitter below).
set -euo pipefail
ulimit -c 0
ml GCC/12.3.0 OpenMPI/4.1.5 InterProScan/5.74-105.0

ROOT=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final
cd "$ROOT"
IN=functional_annotation/input
OUT=functional_annotation/interproscan/output
TMP=functional_annotation/interproscan/tmp/${ACC}
mkdir -p "$TMP"

interproscan.sh \
  -i "$IN/${ACC}.all.pep.fa" \
  -T "$TMP" \
  -cpu 28 \
  -goterms \
  -pa \
  -dra \
  -f TSV,JSON,GFF3 \
  -b "${OUT}/${ACC}" \
  --disable-precalc

echo "[done] ${ACC}"
