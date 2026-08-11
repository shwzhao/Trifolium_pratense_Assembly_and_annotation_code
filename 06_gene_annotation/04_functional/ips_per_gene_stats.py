#!/usr/bin/env python3
"""Compute per-gene InterProScan annotation rates by collapsing transcript IDs to gene IDs."""
import os
import sys
import re

IPS_DIR = "/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final/functional_annotation/interproscan/output"

HAPS = [
    ("HEN17-A07_R.hap1", 29393),
    ("HEN17-A07_R.hap2", 29130),
    ("Emerson_R.hap1",   29059),
    ("Emerson_R.hap2",   29090),
]

ISOFORM_SUFFIX = re.compile(r"\.\d+$")


def gene_of(tx):
    return ISOFORM_SUFFIX.sub("", tx)


def scan(tsv_path):
    any_sig = set()
    pfam = set()
    interpro = set()
    go = set()
    with open(tsv_path, "r") as fh:
        for line in fh:
            fields = line.rstrip("\n").split("\t")
            if len(fields) < 12:
                continue
            g = gene_of(fields[0])
            any_sig.add(g)
            if fields[3] == "Pfam":
                pfam.add(g)
            if fields[11] != "-" and fields[11].startswith("IPR"):
                interpro.add(g)
            if len(fields) >= 14 and fields[13] != "-" and "GO:" in fields[13]:
                go.add(g)
    return any_sig, pfam, interpro, go


def pct(n, d):
    return 100.0 * n / d


def main():
    results = []
    for stem, total in HAPS:
        tsv = os.path.join(IPS_DIR, f"{stem}.tsv")
        print(f"scanning {tsv} ...", file=sys.stderr, flush=True)
        any_sig, pfam, interpro, go = scan(tsv)
        results.append((stem, total, len(any_sig), len(pfam), len(interpro), len(go)))
        print(
            f"  {stem}: total={total}  any={len(any_sig)}  Pfam={len(pfam)}  IPR={len(interpro)}  GO={len(go)}",
            file=sys.stderr, flush=True,
        )

    print("\n=== Per-gene InterProScan annotation rates ===\n")
    hdr = ("Category", *[stem for stem, _, *_ in results])
    print("| " + " | ".join(hdr) + " |")
    print("|" + "|".join(["---"] * len(hdr)) + "|")

    def row(label, idx):
        cells = [label]
        for stem, total, a, p, i, g in results:
            val = (a, p, i, g)[idx]
            cells.append(f"{val:,} / {total:,} ({pct(val, total):.1f}%)")
        print("| " + " | ".join(cells) + " |")

    row("Pfam domain (InterProScan)", 1)
    row("InterPro entry",             2)
    row("GO term (InterProScan)",     3)
    row("Any InterProScan signature", 0)


if __name__ == "__main__":
    main()
