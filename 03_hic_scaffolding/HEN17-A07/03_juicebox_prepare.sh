#!/bin/bash

ln -s /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Hen17-A07/Hen17-A07.hic.hap.p_ctg.fa .
samtools faidx Hen17-A07.hic.hap.p_ctg.fa
/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-021/shwzhao/bin/software/HapHiC/scripts/../utils/juicer pre -a -q 1 -o out_JBAT /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Hen17-A07/HiC.filtered.bam scaffolds.raw.agp Hen17-A07.hic.hap.p_ctg.fa.fai >out_JBAT.log 2>&1
(java -Djava.awt.headless=true -jar -Xmx32G /pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-021/shwzhao/bin/software/HapHiC/scripts/../utils/juicer_tools.1.9.9_jcuda.0.8.jar pre out_JBAT.txt out_JBAT.hic.part <(cat out_JBAT.log | grep PRE_C_SIZE | awk '{print $2" "$3}')) && (mv out_JBAT.hic.part out_JBAT.hic)
