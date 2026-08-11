




# sed 's/>.*chromosome: />chr/; s/>.*contig: />/;s/>.*organelle: />/; s/,.*//;s/plastid://' GCA_965615655.1_drTriBocc1.hap1.1_genomic.fna > Trifolium_bocconei.hap1.fa

sed 's/>.*chromosome: />chr/; s/>.*contig: />/;s/>.*organelle: />/; s/,.*//;s/plastid://' GCA_965615655.1_drTriBocc1.hap1.1_genomic.fna \
  | awk '{if($1~/>chr/) print $0"a";else print}' \
  > Trifolium_bocconei.hap1.fa

sed 's/>.*chromosome: />chr/; s/>.*contig: />/;s/>.*organelle: />/; s/,.*//;s/plastid://' GCA_965615745.1_drTriBocc1.hap2.1_genomic.fna \
  | awk '{if($1~/>chr/) print $0"b";else print}' \
  > Trifolium_bocconei.hap2.fa


cat Trifolium_bocconei.hap1.fa Trifolium_bocconei.hap2.fa > Trifolium_bocconei.genome.fa


