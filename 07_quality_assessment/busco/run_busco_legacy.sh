#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 10
#SBATCH -J run.busco.legacy
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

set -euo pipefail
ulimit -c 0

lineage=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-021/shwzhao/bin/software/BUSCO/embryophyta_odb10
thread=10
article_sup=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final/Article_sup

mkdir -p legacy
cd legacy

run_busco() {
    local genome="$1"
    local sample="$2"
    conda run -n busco6.0.0 busco \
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

run_busco "${article_sup}/GCA_000583005.2_Tp1.0_genomic.fna"                                  Tatra_2016
run_busco "${article_sup}/GCA_900079335.1_Trpr_genomic.fna"                                   MilvusB_2016
run_busco "${article_sup}/GCA_900292005.1_Trifolium_pratense_genome_v3_genomic.fna"           Milvus_2018
run_busco "${article_sup}/GCF_020283565.1_ARS_RC_1.1_genomic.fna"                             ARS_RC_1.1_2021
run_busco "${article_sup}/GCA_949352195.3_trifolium_pratense_var_milvus_v3_genomic.fna"       Milvus_2023

# grep -E "C:.*%\[S:.*%,D:.*%\],F:.*%,M:.*%,n:.*" legacy/*/short_summary.specific.embryophyta_odb10.*.txt
