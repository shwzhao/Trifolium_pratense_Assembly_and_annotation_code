#!/usr/bin/env python3
"""Convert a SOI/WGDI collinearity file to JCVI anchors format.

Input (WGDI `.collinearity`):
  # Alignment N: score=... N=K chrA&chrB plus
  gene1 order1 gene2 order2 strand
  ...

Output (JCVI `.anchors`):
  gene_col1<TAB>gene_col2<TAB>score
  ###
  ...

`--swap` emits (gene2, gene1) so the output anchors have species B first.
"""
import argparse
import sys


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("collinearity")
    ap.add_argument("--swap", action="store_true",
                    help="Write gene2 in column 1, gene1 in column 2")
    ap.add_argument("-o", "--out", default="-")
    args = ap.parse_args()

    out = sys.stdout if args.out == "-" else open(args.out, "w")
    score = 100
    with open(args.collinearity) as fh:
        for line in fh:
            if line.startswith("#"):
                # JCVI's read_block requires "###" BEFORE every block (first included).
                # Missing leading "###" silently drops the first block of the file.
                out.write("###\n")
                continue
            parts = line.split()
            if len(parts) < 4:
                continue
            g1, g2 = parts[0], parts[2]
            if args.swap:
                g1, g2 = g2, g1
            out.write(f"{g1}\t{g2}\t{score}\n")
    if out is not sys.stdout:
        out.close()


if __name__ == "__main__":
    main()
