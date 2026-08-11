#!/bin/bash
#SBATCH -A hpc2n2025-073
# #SBATCH -C largemem
#SBATCH -c 30
#SBATCH -J run.minimap.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00


# sed 's/>.*chromosome: />chr/;s/>.*contig: />/g;s/,.*//g' GCA_900292005.1_Trifolium_pratense_genome_v3_genomic.fna > GCA_900292005.1.fa
# sed 's/>.*chromosome: />chr/;s/>.*plasmid: />/;s/>.*contig: />/g;s/,.*//g' GCA_949352195.3_trifolium_pratense_var_milvus_v3_genomic.fna > GCA_949352195.3.fa
# sed 's/>.*chromosome: />/;s/>.*plasmid: />/;s/>.*contig: />/g;s/,.*//g' GCA_900079335.1_Trpr_genomic.fna > GCA_900079335.1.fa
# sed 's/>.*group />/;s/>.*ARS_RC_1.1 />/;s/>.*pratense />/;s/,.*//' GCF_020283565.1_ARS_RC_1.1_genomic.fna > GCF_020283565.1.fa

ref=Hen17-A07.a.fa
# asm=Hen17-A07.b.fa
# asm=Qingdao.a.fa
# asm=Qingdao.b.fa
thread=20

# for asm in `echo Hen17-A07.b.fa Qingdao.a.fa Qingdao.b.fa GCA_900079335.1.fa GCA_900292005.1.fa GCA_949352195.3.fa`
# for asm in `echo GCF_020283565.1.fa`
for asm in `echo Trifolium_bocconei.hap1.fa Trifolium_bocconei.hap2.fa Trifolium_occidentale.genome.fa Trifolium_striatum.hap1.fa Trifolium_striatum.hap2.fa Trifolium_fragiferum.genome.fa Trifolium_subterraneum.genome.fa Trifolium_repens.ACLI19.changed.genome.fa`
do

sample=`echo ${asm} | sed 's/\.fa$//'`

minimap2 \
  -x asm5 \
  ${ref} \
  ${asm} \
  --secondary=no \
  -t ${thread} \
  -o ${sample}.minimap2.Hen17-A07.a.paf
done
