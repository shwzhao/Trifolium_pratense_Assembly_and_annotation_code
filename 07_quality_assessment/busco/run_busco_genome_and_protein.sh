#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 10
#SBATCH -J run.busco.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


# conda activate busco
# busco6.0.0

lineage=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-021/shwzhao/bin/software/BUSCO/embryophyta_odb10
thread=10

run_busco() {
    local genome="$1"
    local sample="$2"

    busco \
      -m genome \
      -i "$genome" \
      -l "$lineage" \
      --force \
      --offline \
      --augustus \
      --augustus_species arabidopsis \
      --cpu "$thread" \
      -r \
      --contig_break 100 \
      -o "$sample"
}

# Note: Qingdao/ holds the Emerson_R assembly; Hen17-A07/ holds the HEN17-A07_R assembly
# (pre-rename source-directory naming; see CLAUDE.md / manuscript for current accession IDs).
genome=../Hen17-A07/05.gapfilling/Hen17-A07.genome.fa; sample=HEN17-A07_R
run_busco ${genome} ${sample}

genome=../Hen17-A07/05.gapfilling/Hen17-A07.a.fa; sample=HEN17-A07_R_hap1
run_busco ${genome} ${sample}

genome=../Hen17-A07/05.gapfilling/Hen17-A07.b.fa; sample=HEN17-A07_R_hap2
run_busco ${genome} ${sample}

genome=../Qingdao/05.gapfilling/Qingdao.genome.fa; sample=Emerson_R
run_busco ${genome} ${sample}

genome=../Qingdao/05.gapfilling/Qingdao.a.fa; sample=Emerson_R_hap1
run_busco ${genome} ${sample}

genome=../Qingdao/05.gapfilling/Qingdao.b.fa; sample=Emerson_R_hap2
run_busco ${genome} ${sample}

# busco \
#   -m genome \
#   -i ${genome} \
#   -l ${lineage} \
#   --force \
#   --offline \
#   --augustus \
#   --augustus_species arabidopsis \
#   --cpu ${thread} \
#   -r \
#   --contig_break 100 \
#   -o ${sample}

# grep -E "C:.*%\[S:.*%,D:.*%\],F:.*%,M:.*%,n:.*" 06_busco.genome/*.busco/short_summary.specific.embryophyta_odb10.*.busco.txt
