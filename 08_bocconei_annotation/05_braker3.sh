#!/bin/bash
#SBATCH -A hpc2n2025-173
# #SBATCH --partition=batch
# #SBATCH --constraint=zen4
#SBATCH -C largemem
#SBATCH -c 20
#SBATCH -J run.braker.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

ml GCCcore/13.3.0
ml parallel/20240722

augustusConfig=/proj/nobackup/hpc2n2024-092/shwzhao/Research_lvdou/Analysis_braker/augustus_config
pep=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Analysis_Braker/pep/pep.combined.cdhit.fa

braker_sif=/proj/nobackup/hpc2n2024-092/shwzhao/Research_lvdou/Analysis_braker/braker3.sif
thread=20

sample=Trifolium_bocconei_hap1_renamed
# bamdir=/proj/nobackup/hpc2n2024-092/shwzhao/Research_lvdou/Analysis_braker/${sample}
bamdir=/proj/nobackup/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Trifolium_bocconei
bam=${bamdir}/ERR13962546.hisat2.bam
genome=$(realpath Trifolium_bocconei.hap1.renamed.fa.new.masked)
scratch=${PWD}/tmp_scratch
# mkdir -p ${scratch}

apptainer exec \
  --no-home \
  -B ${PWD}:${PWD} \
  -B ${augustusConfig}:${augustusConfig} \
  -B $(dirname ${genome}):$(dirname ${genome}) \
  -B $(dirname ${pep}):$(dirname ${pep}) \
  -B ${bamdir}:${bamdir} \
  -B ${scratch}:/scratch \
  ${braker_sif} braker.pl \
  --genome=${genome} \
  --species=${sample} \
  --prot_seq=${pep} \
  --bam=${bam} \
  --threads ${thread} \
  --AUGUSTUS_CONFIG_PATH=${augustusConfig} \
  --workingdir=${PWD}/${sample}_braker \
  --nocleanup
