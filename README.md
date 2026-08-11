# Assembly and annotation code — *Trifolium pratense* haplotype-resolved genomes

Scripts used to produce the two haplotype-resolved, chromosome-scale assemblies of red
clover (*Trifolium pratense* L.) reported in the accompanying Scientific Data manuscript,
together with the annotation, quality-assessment and comparative-genomics steps described
in its Methods.

These are the scripts as they were run, not a rewritten pipeline. They are SLURM batch
scripts (48 of 57 carry `#SBATCH` headers) written for one HPC system, and 41 of the 67
files contain absolute paths specific to that system. They are published so that every
parameter actually used is inspectable; running them elsewhere requires editing the paths
and the scheduler directives at the top of each file.

## Accession naming

The manuscript names the two accessions **HEN17-A07** and **Emerson**. In the original
working directories the second accession was called `Qingdao`, and that name still appears
inside some scripts (paths, job names, output prefixes). `Qingdao` and `Emerson` are the
same accession — BioSample SAMN21557598, HiFi reads SRR18748591. Directories here use the
manuscript's names.

Haplotypes are `hap1`/`hap2` during assembly and are renamed `chrNa`/`chrNb` (N = 1–7)
after curation. The a/b suffix records hifiasm's arbitrary haplotype assignment and does
not imply parental origin.

## Layout, and how it maps to the Methods

| Directory | Methods section |
|---|---|
| `01_data_acquisition/` | Data acquisition |
| `02_assembly/` | Haplotype-resolved assembly |
| `03_hic_scaffolding/` | Hi-C scaffolding and manual curation |
| `04_gapfill_filter/` | Gap filling and sequence filtering |
| `05_repeat_annotation/` | Repeat annotation |
| `06_gene_annotation/` | Gene annotation |
| `07_quality_assessment/` | Assembly quality assessment; Technical Validation |
| `08_bocconei_annotation/` | Gene annotation of *T. bocconei* for comparative genomics |
| `09_comparative_genomics/` | Comparative genomics |
| `10_circos/` | Figure 4 (genome landscape Circos plots) |

### 01_data_acquisition
`01_download_sra.sh` retrieves the raw data from SRA (prefetch + fasterq-dump);
`02_fastp_qc.sh` runs read QC; `03_genome_survey_jellyfish.sh` counts k-mers for the
GenomeScope2 survey (k = 31, ploidy = 2) that gave the heterozygosity and genome-size
estimates in Figure 1.

### 02_assembly
One hifiasm run per accession, both in Hi-C mode. The two are not interchangeable:
`hifiasm_HEN17-A07.sh` additionally passes Oxford Nanopore ultra-long reads
(SRR15433793) via `--ul`, which the Emerson assembly does not use.

### 03_hic_scaffolding
Per accession, in order: Hi-C alignment and first HapHiC pass
(`01_hic_align_and_haphic.sh` — BWA-MEM `-5SP`, samblaster, HapHiC `filter_bam --nm 3`,
then HapHiC with `--phasing_weight 0`), a second HapHiC pass (`02_haphic_round2.sh`),
and the juicer/Juicebox round trip for manual curation (`03_juicebox_prepare.sh`,
`04_juicebox_post.sh`). HEN17-A07 has one additional review pass
(`05_juicebox_review.sh`).

**Manual curation is not reproducible from these scripts.** They build the `.hic` and
`.assembly` files that go into Juicebox and convert the reviewed `.assembly` back; the
corrections themselves were made by hand in the Juicebox GUI (v1.11.08). The curated
`.assembly` files, not the scripts, are the record of what was changed.

### 04_gapfill_filter
`00_pmat_organelle_reference.sh` assembles the organellar genomes that the filtering step
uses as its BLASTN reference. Then per accession: quarTeT GapFiller with HiFi reads
(`01_quartet_gapfiller.sh`); removal of organelle-derived contigs (BLASTN, identity > 85%)
and of unanchored contigs redundant with chromosomal sequence (minimap2, > 90% coverage and
> 95% identity) (`02_remove_organelle_redundant.sh`); and HiFi read mapping for the
per-chromosome coverage check (`03_hifi_coverage.sh`).

### 05_repeat_annotation
EDTA on the combined hap1 + hap2 assembly of each accession, then soft-masking with the
resulting library. LAI is computed from EDTA intermediates.

### 06_gene_annotation
`00_protein_db/build_protein_db.sh` builds the combined protein evidence set used for both
accessions and for *T. bocconei*. Then per accession: BRAKER3 (`01_braker3.sh`, with
`02_braker3_continue.sh` for restarts), and PASA for UTRs and refinement (`03_pasa.sh`).
The Python helpers renumber and filter GTF (`rename_gtf.py`, `rename_pasa_gtf.py`,
`filter_gtf_by_genes.py`).

Note the directory-to-accession mapping, which is not obvious from the original tree: the
working directory `Analysis_Braker` is **Emerson** and `Analysis_Braker2` is
**HEN17-A07**. Files here are placed under the accession they belong to.

`04_functional/` holds the homology searches for functional annotation: BLASTP against NR
(`run_nr.sbatch`) and Swiss-Prot (`run_sprot.sbatch`), plus `run_eggnog.sbatch`,
`run_interproscan.sbatch` and `ips_per_gene_stats.py`.

Two of these do not match the Methods as currently written, and the text should be
reconciled with them before submission:

- The Methods state that eggNOG, GO and KEGG annotation used the EggNOG-mapper **web
  server**. A local batch script (`run_eggnog.sbatch`) also exists. Whichever was used for
  the reported numbers is what the Methods should say.
- **InterProScan does not appear anywhere in the manuscript**, but it was run
  (`run_interproscan.sbatch`, and `ips_*.out` logs in the working directory). Either the
  results are not used, in which case the script can be dropped from the release, or they
  are, in which case InterProScan needs a sentence in the Methods and a version number.

### 07_quality_assessment
BUSCO in genome and protein modes (`busco/`); Merqury QV and k-mer completeness, k = 21
(`merqury/`); quarTeT TeloExplorer with the plant motif TTTAGGG (`telomere/`); Hi-C
contact maps for the finished assemblies (`hic_contact_map/`, per accession); minimap2
dot plots against published references (`dotplot/`). Per-chromosome HiFi coverage is in
`04_gapfill_filter/*/03_hifi_coverage.sh`, where it runs in the pipeline.

### 08_bocconei_annotation
Structural annotation of the public *T. bocconei* hap1 assembly (GCA_965615655.1), which
has no published gene annotation: read QC, HISAT2 alignment of ERR13962546, EDTA and
soft-masking, BRAKER3 with the same protein database as above, BUSCO, and LiftOn.

### 09_comparative_genomics
Kept in the stages of the original working tree: `00_input/` prepares WGDI-format GFF and
renames peptide headers; `01_blast/` runs the all-vs-all BLASTP; `02_wgdi/` builds the
WGDI configs and runs collinearity, block filtering and Ks; `03_orthologs/` filters
synteny blocks; `04_jcvi/` orders the sequence IDs for the JCVI figure (three variants,
for 10-species, 11-species and the final species set); `scripts/` holds SOI filtering,
anchor conversion and the dot plots; `orthofinder/` holds the OrthoFinder runs, the
longest-isoform selection and Ks for newly added pairs.

### 10_circos
Scripts behind Figure 4: WGDI input preparation, the per-haplotype WGDI run, track
generation (`make_tracks.py`), collinearity-to-links conversion
(`collinearity_to_links.py`) and Circos config assembly.

## Software versions

As stated in the Methods: hifiasm v0.19.8, HapHiC v1.0.7, juicer_tools v1.9.9, Juicebox
v1.11.08, BWA-MEM v0.7.18, samblaster v0.1.26, quarTeT v1.2.5, BLASTN v2.13, minimap2
v2.30, EDTA v2.2.2, BRAKER3 v3.0.8, PASA v2.5.3, HISAT2 v2.2.1, BUSCO v6.0.0
(embryophyta_odb10, n = 1,614), Merqury v1.3, GenomeScope2 v2.0.

## Completeness

Every script in the working tree is here except three things, all deliberate. Coverage was
checked by content hash rather than by filename, since files were renamed on the way in:
105 of the 107 distinct script contents in the tree are present.

- **Assembly scripts for *T. striatum*.** *T. striatum* appears in this study only as one
  of the comparison species in the synteny figure, and the Methods do not describe
  assembling it; including the scripts would claim work the manuscript does not report.
- `Analysis_ragtag_scaffold/run.ragtag.sh` — a template with its `ref=` and `contig=`
  variables left empty. It was never run and RagTag is not part of the Methods.
- `Analysis_Braker/run.test.sh` — a scheduler test that echoes "hello world".

Manual Juicebox curation, and the EggNOG-mapper web server if that is what produced the
reported functional annotation, are steps with no script by their nature; see the relevant
sections above.

## Custom code

All 17 custom Python scripts written for this study are included: `rename_gtf.py` (×2
accessions), `rename_pasa_gtf.py`, `filter_gtf_by_genes.py`, `ips_per_gene_stats.py`,
`gff_to_wgdi.py`, `rename_ensembl_pep.py`, `filter_blocks.py`, `reorder_seqids.py`,
`reorder_seqids_10sp.py`, `reorder_seqids_11sp.py`, `of3_to_of2_orthologues.py`,
`soi_to_anchors.py`, `split_tdub.py`, `pick_longest_isoform.py`, `collinearity_to_links.py`,
`make_tracks.py`.

The manuscript's Code Availability section currently reads "No custom code was generated in
this study." That is not accurate — these total roughly 2,300 lines — and it needs
rewriting to point at this repository once it has a DOI.
