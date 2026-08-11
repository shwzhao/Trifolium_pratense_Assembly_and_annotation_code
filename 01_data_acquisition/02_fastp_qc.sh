#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 20
#SBATCH -J run.qc.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

thread=20

for sample in `echo SRR15433790 SRR15433791 SRR15433792 SRR15433795 SRR18748592`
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
  -h ${sample}.qc.html \
  -j ${sample}.qc.json \
  -w ${thread}
done

