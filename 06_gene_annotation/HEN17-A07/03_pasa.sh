#!/bin/bash
#SBATCH -A hpc2n2025-055
#SBATCH -C largemem
#SBATCH -c 20
#SBATCH -J run.pasa.2.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

#!/bin/bash
# ============================================================
# 变量设置 - 换样本只需修改这里
# ============================================================
sample=HEN17-A07_R
genome=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Analysis_EDTA/${sample}.genome.fa.new.masked
braker_dir=${PWD}/${sample}_braker_v2
stringtie_dir=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Analysis_Braker2/HEN17-A07_R_braker/GeneMark-ETP/rnaseq/stringtie
transcripts=${stringtie_dir}/transcripts_merged.fasta
pasa_sif=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Analysis_Braker/pasa.sif
thread=20
db=${PWD}/pasa_${sample}.sqlite  # 每个样本独立数据库

# ============================================================
# 第零步：生成配置文件（每个样本独立）
# ============================================================
# mkdir -p ${PWD}/tmp_scratch

# singularity exec \
#   -B $PWD:$PWD \
#   ${pasa_sif} \
#   cp /usr/local/src/PASApipeline/pasa_conf/pasa.alignAssembly.Template.txt \
#   ${PWD}/alignAssembly.${sample}.config

# singularity exec \
#   -B $PWD:$PWD \
#   ${pasa_sif} \
#   cp /usr/local/src/PASApipeline/pasa_conf/pasa.annotationCompare.Template.txt \
#   ${PWD}/annotCompare.${sample}.config

# 修改配置文件
# sed -i "s|DATABASE=<__DATABASE__>|DATABASE=${db}|" \
#   ${PWD}/alignAssembly.${sample}.config

# sed -i "s|DATABASE=<__DATABASE__>|DATABASE=${db}|" \
#   ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MIN_PERCENT_OVERLAP=<__MIN_PERCENT_OVERLAP__>|--MIN_PERCENT_OVERLAP=30|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MIN_PERCENT_PROT_CODING=<__MIN_PERCENT_PROT_CODING__>|--MIN_PERCENT_PROT_CODING=20|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MIN_PERID_PROT_COMPARE=<__MIN_PERID_PROT_COMPARE__>|--MIN_PERID_PROT_COMPARE=30|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MIN_PERCENT_LENGTH_FL_COMPARE=<__MIN_PERCENT_LENGTH_FL_COMPARE__>|--MIN_PERCENT_LENGTH_FL_COMPARE=70|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MIN_PERCENT_LENGTH_NONFL_COMPARE=<__MIN_PERCENT_LENGTH_NONFL_COMPARE__>|--MIN_PERCENT_LENGTH_NONFL_COMPARE=70|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MIN_FL_ORF_SIZE=<__MIN_FL_ORF_SIZE__>|--MIN_FL_ORF_SIZE=50|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MIN_PERCENT_ALIGN_LENGTH=<__MIN_PERCENT_ALIGN_LENGTH__>|--MIN_PERCENT_ALIGN_LENGTH=70|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MIN_PERCENT_OVERLAP_GENE_REPLACE=<__MIN_PERCENT_OVERLAP_GENE_REPLACE__>|--MIN_PERCENT_OVERLAP_GENE_REPLACE=70|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--STOMP_HIGH_PERCENTAGE_OVERLAPPING_GENE=<__STOMP_HIGH_PERCENTAGE_OVERLAPPING_GENE__>|--STOMP_HIGH_PERCENTAGE_OVERLAPPING_GENE=100|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--TRUST_FL_STATUS=<__TRUST_FL_STATUS__>|--TRUST_FL_STATUS=0|' ${PWD}/annotCompare.${sample}.config
# sed -i 's|--MAX_UTR_EXONS=<__MAX_UTR_EXONS__>|--MAX_UTR_EXONS=10|' ${PWD}/annotCompare.${sample}.config
# sed -i '/--GENETIC_CODE/d' ${PWD}/annotCompare.${sample}.config

# alignAssembly.config 参数
# sed -i 's|--MIN_PERCENT_ALIGNED=<__MIN_PERCENT_ALIGNED__>|--MIN_PERCENT_ALIGNED=80|' ${PWD}/alignAssembly.${sample}.config
# sed -i 's|--MIN_AVG_PER_ID=<__MIN_AVG_PER_ID__>|--MIN_AVG_PER_ID=95|' ${PWD}/alignAssembly.${sample}.config

# ============================================================
# 第一步：seqclean
# ============================================================
# singularity exec \
#   -B $PWD:$PWD \
#   -B ${stringtie_dir}:${stringtie_dir} \
#   ${pasa_sif} \
#   seqclean ${transcripts}

# ============================================================
# 第二步：比对和组装
# ============================================================
# apptainer exec \
#   --no-home \
#   -B $PWD:$PWD \
#   -B $(dirname ${genome}):$(dirname ${genome}) \
#   -B ${stringtie_dir}:${stringtie_dir} \
#   -B ${PWD}/tmp_scratch:/scratch \
#   ${pasa_sif} \
#   bash -lc '
#     export TMPDIR=/scratch
#     export TMP=/scratch
#     export TEMP=/scratch
#     /usr/local/src/PASApipeline/Launch_PASA_pipeline.pl \
#       -c '"${PWD}"'/alignAssembly.'"${sample}"'.config \
#       -C -R \
#       -g '"${genome}"' \
#       -t '"${transcripts}"'.clean \
#       -T \
#       -u '"${transcripts}"' \
#       --ALIGNERS gmap,blat \
#       --CPU '"${thread}"' \
#       --MAX_INTRON_LENGTH 60000 \
#       --stringent_alignment_overlap 30.0
#   '

# ============================================================
# 第三步：加载现有注释
# ============================================================
# apptainer exec \
#   --no-home \
#   -B $PWD:$PWD \
#   -B $(dirname ${genome}):$(dirname ${genome}) \
#   -B ${PWD}/tmp_scratch:/scratch \
#   ${pasa_sif} \
#   bash -lc '
#     /usr/local/src/PASApipeline/scripts/Load_Current_Gene_Annotations.dbi \
#       -c '"${PWD}"'/alignAssembly.'"${sample}"'.config \
#       -g '"${genome}"' \
#       -P '"${braker_dir}"'/braker.standard.gtf
#   '

# ============================================================
# 第四步：注释更新
# ============================================================
apptainer exec \
  --no-home \
  -B $PWD:$PWD \
  -B $(dirname ${genome}):$(dirname ${genome}) \
  -B ${stringtie_dir}:${stringtie_dir} \
  -B ${PWD}/tmp_scratch:/scratch \
  ${pasa_sif} \
  bash -lc '
    export TMPDIR=/scratch
    export TMP=/scratch
    export TEMP=/scratch
    /usr/local/src/PASApipeline/Launch_PASA_pipeline.pl \
      -c '"${PWD}"'/annotCompare.'"${sample}"'.config \
      -A \
      -g '"${genome}"' \
      -t '"${transcripts}"'.clean \
      --CPU '"${thread}"'
  '
