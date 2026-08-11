#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 20
#SBATCH -J run.busco.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

lineage=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-021/shwzhao/bin/software/BUSCO/embryophyta_odb10
thread=20

for pep in `ls *.pep.fa`
do

sample=`echo $pep | sed 's/.genome.longest.pep.fa//g'`

busco \
  -m prot \
  -i ${pep} \
  -l ${lineage} \
  --cpu ${thread} \
  -o ${sample}
done
