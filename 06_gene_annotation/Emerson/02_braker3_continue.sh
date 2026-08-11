#!/bin/bash
#SBATCH -A hpc2n2026-157
#SBATCH --partition=batch
#SBATCH --constraint=zen4
# #SBATCH -C largemem
#SBATCH -c 28
#SBATCH -J run.braker_Emerson_R.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

augustusConfig=/proj/nobackup/hpc2n2024-092/shwzhao/Research_lvdou/Analysis_braker/augustus_config
pep=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Analysis_Braker/pep/pep.combined.cdhit.fa
braker_sif=/proj/nobackup/hpc2n2024-092/shwzhao/Research_lvdou/Analysis_braker/braker3.sif
thread=28
sample=Emerson_R
bamdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/data_RNA/Analysis_hisat2_Emerson_R
bam=$(ls ${bamdir}/*.bam | xargs | sed 's/ /,/g')
genome=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Analysis_EDTA/Emerson_R.genome.fa.new.masked


singularity exec \
  -B $PWD:$PWD \
  -B ${augustusConfig}:${augustusConfig} \
  -B ${PWD}/tmp_scratch:/scratch \
  -B $(dirname ${genome}):$(dirname ${genome}) \
  ${braker_sif} braker.pl \
  --genome=${genome} \
  --species=${sample} \
  --threads ${thread} \
  --AUGUSTUS_CONFIG_PATH=${augustusConfig} \
  --workingdir=${PWD}/${sample}_braker \
  --useexisting \
  --skipGeneMark-ETP \
  --gmetp_results_dir=${PWD}/${sample}_braker/GeneMark-ETP \
  --nocleanup

# singularity exec \
#   -B ${PWD}:${PWD} \
#   -B ${augustusConfig}:${augustusConfig} \
#   -B $(dirname ${genome}):$(dirname ${genome}) \
#   -B $(dirname ${pep}):$(dirname ${pep}) \
#   -B ${bamdir}:${bamdir} \
#   -B ${PWD}/tmp_scratch:/scratch \
#   ${braker_sif} braker.pl \
#   --genome=${genome} \
#   --species=${sample} \
#   --prot_seq=${pep} \
#   --bam=${bam} \
#   --threads ${thread} \
#   --AUGUSTUS_CONFIG_PATH=${augustusConfig} \
#   --workingdir=${PWD}/${sample}_braker \
#   --nocleanup
