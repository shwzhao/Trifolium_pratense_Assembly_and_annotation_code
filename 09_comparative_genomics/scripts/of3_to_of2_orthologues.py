#!/usr/bin/env python3
"""Reshape OrthoFinder3 flat per-species Orthologues TSVs into the OrthoFinder2
nested layout that SOI (OrthoIndex) expects.

OrthoFinder3 layout (input):
  <src>/Orthologues/<sp>.pep.tsv
  columns: Orthogroup, Species, <sp>.pep, Orthologs
  One row per (sp, other) pair; cols 3 and 4 are comma-space separated gene lists.

OrthoFinder2 layout (output):
  <dst>/Orthologues/Orthologues_<sp>.pep/<sp>.pep__v__<sp'>.pep.tsv
  columns: Orthogroup, <sp>.pep, <sp'>.pep
"""
import argparse
import os
import sys
from collections import defaultdict


def parse_flat_tsv(path):
    sp_self = None
    rows_by_other = defaultdict(list)
    with open(path) as fh:
        header = fh.readline().rstrip("\n").split("\t")
        if len(header) != 4:
            sys.exit(f"Unexpected header in {path}: {header}")
        sp_self = header[2]
        for line in fh:
            parts = line.rstrip("\n").split("\t")
            if len(parts) != 4:
                continue
            og, sp_other, genes_self, genes_other = parts
            rows_by_other[sp_other].append((og, genes_self, genes_other))
    return sp_self, rows_by_other


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True,
                    help="OrthoFinder3 Results dir (contains Orthologues/)")
    ap.add_argument("--dst", required=True,
                    help="Output OrthoFinder2-style Results dir")
    args = ap.parse_args()

    src_ortho = os.path.join(args.src, "Orthologues")
    if not os.path.isdir(src_ortho):
        sys.exit(f"No Orthologues/ in {args.src}")

    dst_ortho = os.path.join(args.dst, "Orthologues")
    os.makedirs(dst_ortho, exist_ok=True)

    flat_files = sorted(f for f in os.listdir(src_ortho) if f.endswith(".tsv"))
    total_pairs = 0
    for fn in flat_files:
        sp_self, rows_by_other = parse_flat_tsv(os.path.join(src_ortho, fn))
        out_dir = os.path.join(dst_ortho, f"Orthologues_{sp_self}")
        os.makedirs(out_dir, exist_ok=True)
        for sp_other, rows in rows_by_other.items():
            out_file = os.path.join(out_dir, f"{sp_self}__v__{sp_other}.tsv")
            with open(out_file, "w") as fh:
                fh.write(f"Orthogroup\t{sp_self}\t{sp_other}\n")
                for og, genes_self, genes_other in rows:
                    fh.write(f"{og}\t{genes_self}\t{genes_other}\n")
            total_pairs += 1
        print(f"  {sp_self}: {len(rows_by_other)} partner species")

    # Symlink siblings SOI occasionally consults
    for sib in ("Orthogroups", "WorkingDirectory", "Species_Tree",
                "Gene_Duplication_Events"):
        src_sib = os.path.abspath(os.path.join(args.src, sib))
        dst_sib = os.path.join(args.dst, sib)
        if os.path.isdir(src_sib) and not os.path.exists(dst_sib):
            os.symlink(src_sib, dst_sib)

    print(f"Wrote {total_pairs} pairwise ortholog TSVs under {dst_ortho}")


if __name__ == "__main__":
    main()
