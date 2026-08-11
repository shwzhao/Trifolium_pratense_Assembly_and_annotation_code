#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 10
#SBATCH -J run.softmask.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


genome=Trifolium_bocconei.hap1.renamed.fa
rmout=Trifolium_bocconei.hap1.renamed.fa.mod.EDTA.anno/Trifolium_bocconei.hap1.renamed.fa.mod.EDTA.TEanno.out
thread=10

perl /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-021/shwzhao/bin/miniforge3/envs/edta2.2.2/share/EDTA/bin/make_masked.pl \
  -genome ${genome} \
  -minlen 80 \
  -hardmask 0 \
  -t ${thread} \
  -rmout ${rmout}
