#!/usr/bin/env python3
"""Split Tdub into Tdub_A (8 chroms, dominant) and Tdub_B (7 chroms) subgenomes.

Generates:
  04_jcvi/Tdub_A.bed, Tdub_B.bed   (filtered from Tdub.bed)
  04_jcvi/Medi.Tdub_A.anchors      (filtered from Medi.Tdub.anchors col 2)
  04_jcvi/Tdub_B.Tocc.anchors      (filtered from Tdub.Tocc.anchors col 1)
  04_jcvi/Tdub_A.Tdub_B.anchors    (from Tdub_Tdub collinearity + blockinfo,
                                     young-Ks blocks only)
"""
import csv
import os

ROOT = "/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final"
JCVI = os.path.join(ROOT, "comparative_genomics/04_jcvi")
WGDI = os.path.join(ROOT, "comparative_genomics/02_wgdi")
ORTHO = os.path.join(ROOT, "comparative_genomics/03_orthologs")

TDUB_A = {"1", "2", "3", "4", "7", "8", "10"}
TDUB_B = {"5", "6", "9", "11", "12", "13", "14", "15"}
assert TDUB_A.isdisjoint(TDUB_B)
assert len(TDUB_A) + len(TDUB_B) == 15


def tdub_gene_subgenome_map():
    m = {}
    with open(os.path.join(JCVI, "Tdub.bed")) as f:
        for line in f:
            p = line.split("\t")
            c, g = p[0], p[3]
            if c in TDUB_A:
                m[g] = "A"
            elif c in TDUB_B:
                m[g] = "B"
    return m


def split_bed():
    with open(os.path.join(JCVI, "Tdub.bed")) as src, \
         open(os.path.join(JCVI, "Tdub_A.bed"), "w") as a, \
         open(os.path.join(JCVI, "Tdub_B.bed"), "w") as b:
        for line in src:
            c = line.split("\t", 1)[0]
            if c in TDUB_A:
                a.write(line)
            elif c in TDUB_B:
                b.write(line)


def filter_anchors(in_path, out_path, tdub_col, subgenome):
    """Keep anchor rows whose Tdub gene (col `tdub_col`) belongs to `subgenome`.
    Buffer each block so empty blocks are dropped (jcvi screen rejects them)."""
    m = tdub_gene_subgenome_map()
    kept = 0
    buf = []
    blocks_written = 0
    with open(in_path) as src, open(out_path, "w") as out:
        def flush():
            nonlocal blocks_written
            if not buf:
                return
            # Leading "###" before every block (JCVI read_block requires it;
            # otherwise the first block of the file is silently dropped).
            out.write("###\n")
            for row in buf:
                out.write(row)
            blocks_written += 1
            buf.clear()
        for line in src:
            if line.startswith("#"):
                flush()
                continue
            if not line.strip():
                continue
            parts = line.rstrip("\n").split("\t")
            if len(parts) < 2:
                continue
            if m.get(parts[tdub_col]) == subgenome:
                buf.append(line)
                kept += 1
        flush()
    return kept


def emit_subgenome_paralogs():
    """Build Tdub_A.Tdub_B.anchors from Tdub_Tdub collinearity, keeping only
    young-Ks blocks (median Ks < 0.4, length >= 5) with one chrom in A and one in B."""
    # 1) Select eligible block IDs from blockinfo
    eligible = set()
    with open(os.path.join(WGDI, "Tdub_Tdub/Tdub_Tdub.blockinfo.csv")) as f:
        for row in csv.DictReader(f):
            try:
                ks = float(row["ks_median"]); n = int(float(row["length"]))
            except ValueError:
                continue
            c1, c2 = row["chr1"], row["chr2"]
            if n < 5 or ks >= 0.4 or ks <= 0:
                continue
            if (c1 in TDUB_A and c2 in TDUB_B) or (c1 in TDUB_B and c2 in TDUB_A):
                eligible.add(row["id"])

    # 2) Walk collinearity file; emit kept blocks as anchors (col 1 = A, col 2 = B).
    out = open(os.path.join(JCVI, "Tdub_A.Tdub_B.anchors"), "w")
    gene_map = tdub_gene_subgenome_map()
    keep_block = False
    blocks_kept = 0
    pairs_kept = 0
    with open(os.path.join(WGDI, "Tdub_Tdub/Tdub_Tdub.collinearity")) as fh:
        for line in fh:
            if line.startswith("# Alignment"):
                bid = line.split()[2].rstrip(":")
                keep_block = bid in eligible
                if keep_block:
                    # Leading "###" before every block — JCVI read_block requires it.
                    out.write("###\n")
                    blocks_kept += 1
                continue
            if not keep_block:
                continue
            parts = line.split()
            if len(parts) < 4:
                continue
            g1, g2 = parts[0], parts[2]
            s1 = gene_map.get(g1); s2 = gene_map.get(g2)
            if s1 == "A" and s2 == "B":
                out.write(f"{g1}\t{g2}\t100\n"); pairs_kept += 1
            elif s1 == "B" and s2 == "A":
                out.write(f"{g2}\t{g1}\t100\n"); pairs_kept += 1
    out.close()
    return blocks_kept, pairs_kept


def main():
    split_bed()
    ka = filter_anchors(os.path.join(JCVI, "Medi.Tdub.anchors"),
                         os.path.join(JCVI, "Medi.Tdub_A.anchors"),
                         tdub_col=1, subgenome="A")
    kb = filter_anchors(os.path.join(JCVI, "Tdub.Tocc.anchors"),
                         os.path.join(JCVI, "Tdub_B.Tocc.anchors"),
                         tdub_col=0, subgenome="B")
    blocks, pairs = emit_subgenome_paralogs()
    print(f"Tdub_A.bed / Tdub_B.bed written ({len(TDUB_A)} vs {len(TDUB_B)} chroms)")
    print(f"Medi.Tdub_A.anchors: kept {ka} pair lines")
    print(f"Tdub_B.Tocc.anchors: kept {kb} pair lines")
    print(f"Tdub_A.Tdub_B.anchors: {blocks} blocks, {pairs} pair lines")


if __name__ == "__main__":
    main()
