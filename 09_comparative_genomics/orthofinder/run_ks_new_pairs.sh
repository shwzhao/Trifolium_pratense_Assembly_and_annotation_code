#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.ks_new_pairs.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=1-00:00:00

set -uo pipefail
cd /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final

WGDI=comparative_genomics/02_wgdi

# Run 3 Ks jobs in parallel (each single-threaded, plenty of CPU headroom)
(conda run -n wgdi wgdi -ks "$WGDI/Tpra_Tsub/Tpra_Tsub.ini" > "$WGDI/Tpra_Tsub/ks.log" 2>&1 \
    && echo "[done] Tpra_Tsub: $(wc -l < $WGDI/Tpra_Tsub/Tpra_Tsub.ks) lines") &
(conda run -n wgdi wgdi -ks "$WGDI/Tpra_Tdub/Tpra_Tdub.ini" > "$WGDI/Tpra_Tdub/ks.log" 2>&1 \
    && echo "[done] Tpra_Tdub: $(wc -l < $WGDI/Tpra_Tdub/Tpra_Tdub.ks) lines") &
(conda run -n wgdi wgdi -ks "$WGDI/Tpra_Medi/Tpra_Medi.ini" > "$WGDI/Tpra_Medi/ks.log" 2>&1 \
    && echo "[done] Tpra_Medi: $(wc -l < $WGDI/Tpra_Medi/Tpra_Medi.ks) lines") &
wait

# Then -bi and -kp for each (fast)
for X in Tsub Tdub Medi; do
  pair="Tpra_${X}"
  conda run -n wgdi wgdi -bi "$WGDI/$pair/$pair.ini" > "$WGDI/$pair/bi.log" 2>&1 && \
    echo "[bi] $pair: $(wc -l < $WGDI/$pair/$pair.blockinfo.csv) rows"
  conda run -n wgdi wgdi -kp "$WGDI/$pair/$pair.ini" > "$WGDI/$pair/kp.log" 2>&1 && \
    echo "[kp] $pair: $(wc -l < $WGDI/$pair/$pair.kspeaks.csv) rows"
done

echo "[all-done]"
