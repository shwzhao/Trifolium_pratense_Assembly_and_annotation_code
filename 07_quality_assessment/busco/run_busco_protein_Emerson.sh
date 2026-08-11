#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 20
#SBATCH -J run.busco.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00



# grep -E "TprEMR.*aG" braker.longest.pep.fa | sed 's/>//' | seqkit grep -f - braker.renamed.pep.fa > braker.renamed.pep.a.fa
# grep -E "TprEMR.*bG" braker.longest.pep.fa | sed 's/>//' | seqkit grep -f - braker.renamed.pep.fa > braker.renamed.pep.b.fa

lineage=/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-021/shwzhao/bin/software/BUSCO/embryophyta_odb10
thread=10

# pep=braker.longest.pep.fa

# busco \
#   -m prot \
#   -i ${pep} \
#   -l ${lineage} \
#   --cpu 20 \
#   -o Emerson_R.busco

pep=braker.longest.pep.a.fa

busco \
  -m prot \
  -i ${pep} \
  -l ${lineage} \
  --cpu 20 \
  -o Emerson_R.busco.a

# pep=braker.longest.pep.b.fa

# busco \
#   -m prot \
#   -i ${pep} \
#   -l ${lineage} \
#   --cpu 20 \
#   -o Emerson_R.busco.b


