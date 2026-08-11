#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 1
#SBATCH -J run.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00



thread=1

for sample in `echo SRR15433789 SRR15433790 SRR15433791 SRR15433792 SRR15433793 SRR15433794 SRR15433795 SRR18748591 SRR18748592`
do
prefetch \
  ${sample} \
 --max-size u \
 -O .

fasterq-dump ${sample} -e ${thread} -O . -p
done
