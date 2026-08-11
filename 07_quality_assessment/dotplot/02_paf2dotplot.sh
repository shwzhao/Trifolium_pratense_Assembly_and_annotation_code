#!/bin/bash
#SBATCH -A hpc2n2025-173
#SBATCH -C largemem
#SBATCH -c 1
#SBATCH -J run.paf2dotplot.sh
#SBATCH --output=%x.out
#SBATCH --error=%x.err
#SBATCH --time=7-00:00:00

# paf=GCA_900079335.1.minimap2.Hen17-A07.a.paf
# paf=GCA_900292005.1.minimap2.Hen17-A07.a.paf
paf=GCA_949352195.3.minimap2.Hen17-A07.a.paf
# paf=Hen17-A07.b.minimap2.Hen17-A07.a.paf
# paf=Qingdao.a.minimap2.Hen17-A07.a.paf
# paf=Qingdao.b.minimap2.Hen17-A07.a.paf

paf2dotplot.r \
  ${paf} \
  -o ${paf} \
  --break-point \
  -s \
  -p 5

# paf2dotplot.r -h &> paf2dotplot.r.help
