#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 10
#SBATCH -J run.fastp.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

thread=10

for sample in `echo ERR13962546`
do

r1=${sample}_1.fastq
r2=${sample}_2.fastq
R1=${sample}_1.qc.fastq
R2=${sample}_2.qc.fastq

fastp \
  -i ${r1} \
  -I ${r2} \
  -o ${R1} \
  -O ${R2} \
  -h ${sample}.fastp.html \
  -j ${sample}.fastp.json \
  -w ${thread} \
  > ${sample}.fastp.log

echo "######### ${sample} done! #########"
done
