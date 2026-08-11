#!/bin/bash
#SBATCH -A hpc2n2025-173
# #SBATCH -A hpc2n2026-157
# #SBATCH --partition=batch
# #SBATCH --constraint=zen4
#SBATCH -C largemem
#SBATCH -c 8
#SBATCH -J run.pasa_Emerson_R.5.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

genome=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Analysis_EDTA/Emerson_R.genome.fa.new.masked
thread=8

# singularity exec \
#   -B $PWD:$PWD \
#   pasa.sif \
#   seqclean ${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie/transcripts_merged.fasta


# mkdir -p ${PWD}/tmp_scratch

# apptainer exec \
#   --no-home \
#   -B $PWD:$PWD \
#   -B $(dirname ${genome}):$(dirname ${genome}) \
#   -B ${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie:${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie \
#   -B ${PWD}/tmp_scratch:/scratch \
#   pasa.sif \
#   bash -lc '
#     export TMPDIR=/scratch
#     export TMP=/scratch
#     export TEMP=/scratch

#     /usr/local/src/PASApipeline/Launch_PASA_pipeline.pl \
#       -c '"${PWD}"'/alignAssembly.config \
#       -C -R \
#       -g '"${genome}"' \
#       -t '"${PWD}"'/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie/transcripts_merged.fasta.clean \
#       -T \
#       -u '"${PWD}"'/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie/transcripts_merged.fasta \
#       --ALIGNERS gmap,blat \
#       --CPU '"${thread}"' \
#       --MAX_INTRON_LENGTH 60000 \
#       --stringent_alignment_overlap 30.0
#   '


# apptainer exec \
#   --no-home \
#   -B $PWD:$PWD \
#   -B $(dirname ${genome}):$(dirname ${genome}) \
#   -B ${PWD}/tmp_scratch:/scratch \
#   pasa.sif \
#   bash -lc '
#     /usr/local/src/PASApipeline/scripts/Load_Current_Gene_Annotations.dbi \
#       -c '"${PWD}"'/alignAssembly.config \
#       -g '"${genome}"' \
#       -P '"${PWD}"'/Emerson_R_braker_v2/braker.standard.gtf
#   '


apptainer exec \
  --no-home \
  -B $PWD:$PWD \
  -B $(dirname ${genome}):$(dirname ${genome}) \
  -B ${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie:${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie \
  -B ${PWD}/tmp_scratch:/scratch \
  pasa.sif \
  bash -lc '
    export TMPDIR=/scratch
    export TMP=/scratch
    export TEMP=/scratch
    /usr/local/src/PASApipeline/Launch_PASA_pipeline.pl \
      -c '"${PWD}"'/annotCompare.config \
      -A \
      -g '"${genome}"' \
      -t '"${PWD}"'/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie/transcripts_merged.fasta.clean \
      --CPU '"${thread}"'
  '





# singularity exec \
#   --no-home \
#   -B $PWD:$PWD \
#   -B $(dirname ${genome}):$(dirname ${genome}) \
#   -B ${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie:${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie \
#   -B ${PWD}/tmp_scratch:/scratch \
#   pasa.sif \
#   /usr/local/src/PASApipeline/Launch_PASA_pipeline.pl \
#   -c ${PWD}/alignAssembly.config \
#   -C -R \
#   -g ${genome} \
#   -t ${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie/transcripts_merged.fasta.clean \
#   -T \
#   -u ${PWD}/Emerson_R_braker/GeneMark-ETP/rnaseq/stringtie/transcripts_merged.fasta \
#   --ALIGNERS gmap,blat \
#   --CPU ${thread} \
#   --MAX_INTRON_LENGTH 60000 \
#   --stringent_alignment_overlap 30.0
