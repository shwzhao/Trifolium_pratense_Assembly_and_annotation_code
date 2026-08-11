"""
Convert a standard GFF3 (longest-isoform) to WGDI format.

WGDI GFF (6 cols):   chr  start  end  gene_id  order  strand
WGDI lens (3 cols):  chr  length_bp  gene_count

One line per mRNA (the input is already reduced to longest isoform).
`order` is the 1-based rank of the gene by start coord within its chromosome.
Only chromosomes in --keep-chroms are emitted.
`gene_id` is built per the chosen --id-mode to match the peptide FASTA header.
"""
import argparse
import re
import sys
from collections import defaultdict

ID_RE = re.compile(r"ID=([^;]+)")
VERSION_RE = re.compile(r"(?:^|;)version=([^;]+)")


def build_id(attrs: str, mode: str) -> str | None:
    m = ID_RE.search(attrs)
    if not m:
        return None
    raw = m.group(1)
    if mode == "ensembl":
        # strip "transcript:" prefix, append ".<version>" so it matches peptide header
        if raw.startswith("transcript:"):
            raw = raw[len("transcript:"):]
        v = VERSION_RE.search(attrs)
        return f"{raw}.{v.group(1)}" if v else raw
    # mode == "raw": use ID verbatim
    return raw


def read_fai(fai_path: str) -> dict[str, int]:
    lens = {}
    with open(fai_path) as f:
        for line in f:
            parts = line.rstrip("\n").split("\t")
            lens[parts[0]] = int(parts[1])
    return lens


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--gff", required=True)
    ap.add_argument("--fai", help="genome .fai for chromosome lengths (use EITHER this OR --chrom-lengths-from-gff)")
    ap.add_argument("--chrom-lengths-from-gff", action="store_true",
                    help="derive chrom length as max(end) per chrom across all GFF rows")
    ap.add_argument("--keep-chroms", required=True,
                    help="comma-separated chromosome names to keep")
    ap.add_argument("--feature", default="mRNA",
                    help="GFF feature type to use (default mRNA; use 'gene' for Medicago-style)")
    ap.add_argument("--id-mode", choices=["raw", "ensembl"], default="raw")
    ap.add_argument("--pep-fa", help="if given, restrict genes to those present in this peptide FASTA")
    ap.add_argument("--out-gff", required=True)
    ap.add_argument("--out-lens", required=True)
    args = ap.parse_args()

    keep = set(args.keep_chroms.split(","))

    if args.chrom_lengths_from_gff:
        chr_lens = {}
        with open(args.gff) as f:
            for line in f:
                if line.startswith("#") or not line.strip():
                    continue
                p = line.rstrip("\n").split("\t")
                if len(p) < 5:
                    continue
                c, end = p[0], int(p[4])
                if c in keep and (c not in chr_lens or end > chr_lens[c]):
                    chr_lens[c] = end
    else:
        if not args.fai:
            sys.exit("must give --fai or --chrom-lengths-from-gff")
        chr_lens = read_fai(args.fai)

    missing = keep - chr_lens.keys()
    if missing:
        sys.exit(f"chromosome length source missing: {sorted(missing)}")

    pep_ids: set[str] | None = None
    if args.pep_fa:
        pep_ids = set()
        with open(args.pep_fa) as pf:
            for line in pf:
                if line.startswith(">"):
                    pep_ids.add(line[1:].split()[0])

    # collect mRNA rows per chromosome
    rows_by_chr: dict[str, list] = defaultdict(list)
    skipped_no_id = 0
    skipped_no_pep = 0
    with open(args.gff) as f:
        for line in f:
            if line.startswith("#") or not line.strip():
                continue
            p = line.rstrip("\n").split("\t")
            if len(p) < 9 or p[2] != args.feature:
                continue
            chrom = p[0]
            if chrom not in keep:
                continue
            gid = build_id(p[8], args.id_mode)
            if gid is None:
                skipped_no_id += 1
                continue
            if pep_ids is not None and gid not in pep_ids:
                skipped_no_pep += 1
                continue
            start, end, strand = int(p[3]), int(p[4]), p[6]
            rows_by_chr[chrom].append((start, end, gid, strand))

    if skipped_no_id:
        print(f"[warn] skipped {skipped_no_id} mRNA rows without ID", file=sys.stderr)
    if skipped_no_pep:
        print(f"[warn] skipped {skipped_no_pep} mRNA rows not in peptide FASTA", file=sys.stderr)

    # emit WGDI GFF and lens, sorted by chrom (in keep order) then by start
    chrom_order = args.keep_chroms.split(",")
    with open(args.out_gff, "w") as og, open(args.out_lens, "w") as ol:
        for chrom in chrom_order:
            rows = sorted(rows_by_chr.get(chrom, []), key=lambda r: (r[0], r[1]))
            for i, (start, end, gid, strand) in enumerate(rows, 1):
                # WGDI expected order: chr, gene_id, start, end, strand, order
                og.write(f"{chrom}\t{gid}\t{start}\t{end}\t{strand}\t{i}\n")
            ol.write(f"{chrom}\t{chr_lens[chrom]}\t{len(rows)}\n")

    total = sum(len(v) for v in rows_by_chr.values())
    print(f"[ok] wrote {total} genes across {len(chrom_order)} chromosomes")


if __name__ == "__main__":
    main()
