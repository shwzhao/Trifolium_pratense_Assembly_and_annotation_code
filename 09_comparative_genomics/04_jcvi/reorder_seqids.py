"""
Reorder chromosomes in seqids + auto-detect flip orientation so adjacent-track
chromosomes align as cleanly as possible.

Layout (top -> bottom):  Tocc, Tfra, Tpra (pinned), Tstr, Tboc

Reordering: each non-Tpra species is ordered by matching its chromosomes to
the nearest species towards Tpra, using the best orthologous-partner chrom.

Flip decision per chromosome: Spearman rank correlation of orthologous gene
orders against its reference chrom. If negative, the chromosome is drawn
reversed. Flip propagates through the chain:
    flip_T = flip_R  XOR  (correlation < 0)

seqids format: chromosomes prefixed with '-' are drawn in reverse orientation.
"""
from collections import defaultdict
from statistics import median


def read_bed(bed):
    """gene_id -> (chrom, order_within_chrom).  order is 1-based row in bed."""
    m = {}
    counts = defaultdict(int)
    with open(bed) as f:
        for line in f:
            p = line.rstrip("\n").split("\t")
            c, g = p[0], p[3]
            counts[c] += 1
            m[g] = (c, counts[c])
    return m


def spearman(xs, ys):
    n = len(xs)
    if n < 2:
        return 0.0
    rx = sorted(range(n), key=lambda i: xs[i])
    ry = sorted(range(n), key=lambda i: ys[i])
    rank_x = [0] * n
    rank_y = [0] * n
    for r, i in enumerate(rx):
        rank_x[i] = r
    for r, i in enumerate(ry):
        rank_y[i] = r
    d2 = sum((rank_x[i] - rank_y[i]) ** 2 for i in range(n))
    return 1 - 6 * d2 / (n * (n * n - 1))


def collect_pairs(anchors, col1_bed, col2_bed):
    """Return dict (c1, c2) -> list of (order1, order2) for all pairs."""
    m1 = read_bed(col1_bed)
    m2 = read_bed(col2_bed)
    pairs = defaultdict(list)
    with open(anchors) as f:
        for line in f:
            if line.startswith("#") or not line.strip():
                continue
            p = line.split("\t")
            if len(p) < 2:
                continue
            a, b = m1.get(p[0]), m2.get(p[1])
            if a and b:
                pairs[(a[0], b[0])].append((a[1], b[1]))
    return pairs


def best_partner(pairs, target_chroms, ref_chroms, target_is_col1):
    """target_chrom -> (best_ref_chrom, count, correlation)"""
    counts = defaultdict(lambda: defaultdict(list))
    for (c1, c2), orders in pairs.items():
        t, r = (c1, c2) if target_is_col1 else (c2, c1)
        if t in target_chroms and r in ref_chroms:
            # save orders: (order_target, order_ref)
            if target_is_col1:
                counts[t][r].extend(orders)
            else:
                counts[t][r].extend([(o2, o1) for o1, o2 in orders])
    out = {}
    for t, refs in counts.items():
        r_best = max(refs, key=lambda r: len(refs[r]))
        orders = refs[r_best]
        xs = [o[0] for o in orders]  # target orders
        ys = [o[1] for o in orders]  # ref orders
        out[t] = (r_best, len(orders), spearman(xs, ys))
    return out


def reorder_with_flip(target_chroms, anchors, target_bed, ref_bed,
                     ref_order, ref_flip, target_is_col1):
    col1_bed, col2_bed = (target_bed, ref_bed) if target_is_col1 else (ref_bed, target_bed)
    pairs = collect_pairs(anchors, col1_bed, col2_bed)
    best = best_partner(pairs, set(target_chroms), set(ref_order), target_is_col1)

    ref_pos = {c: i for i, c in enumerate(ref_order)}
    ordered = sorted(
        target_chroms,
        key=lambda t: (ref_pos.get(best.get(t, ("", 0, 0))[0], 999),
                       -best.get(t, ("", 0, 0))[1])
    )

    flip = {}
    for t in target_chroms:
        if t not in best:
            flip[t] = False
            continue
        r_chr, _, corr = best[t]
        flip[t] = ref_flip.get(r_chr, False) ^ (corr < 0)
    return ordered, flip


def fmt(chroms, flip):
    # JCVI karyotype: trailing "-" marks reverse orientation (e.g. chr3-)
    return ",".join((c + "-" if flip[c] else c) for c in chroms)


def main():
    base = "/pfs/proj/nobackup/fs/projnb10/hpc2nstor2024-028/shwzhao/Research_GenomeReassembly/Trifolium_pratense/Final/comparative_genomics/04_jcvi"
    tboc = [f"chr{i}a" for i in range(1, 7)]
    tstr = [f"chr{i}a" for i in range(1, 8)]
    tpra = [f"chr{i}" for i in range(1, 8)]
    tfra = [str(i) for i in range(1, 9)]
    tocc = [str(i) for i in range(1, 9)]

    flip_tpra = {c: False for c in tpra}

    # Tfra: order by Tpra (anchors Tpra.Tfra: col1=Tpra col2=Tfra)
    tfra_order, flip_tfra = reorder_with_flip(
        tfra, f"{base}/Tpra.Tfra.anchors",
        f"{base}/Tfra.bed", f"{base}/Tpra.bed",
        tpra, flip_tpra, target_is_col1=False)

    # Tocc: order by Tfra (anchors Tfra.Tocc: col1=Tfra col2=Tocc)
    tocc_order, flip_tocc = reorder_with_flip(
        tocc, f"{base}/Tfra.Tocc.anchors",
        f"{base}/Tocc.bed", f"{base}/Tfra.bed",
        tfra_order, flip_tfra, target_is_col1=False)

    # Tstr: order by Tpra (anchors Tstr.Tpra: col1=Tstr col2=Tpra)
    tstr_order, flip_tstr = reorder_with_flip(
        tstr, f"{base}/Tstr.Tpra.anchors",
        f"{base}/Tstr.bed", f"{base}/Tpra.bed",
        tpra, flip_tpra, target_is_col1=True)

    # Tboc: order by Tstr (anchors Tboc.Tstr: col1=Tboc col2=Tstr)
    tboc_order, flip_tboc = reorder_with_flip(
        tboc, f"{base}/Tboc.Tstr.anchors",
        f"{base}/Tboc.bed", f"{base}/Tstr.bed",
        tstr_order, flip_tstr, target_is_col1=True)

    # Write seqids: Tocc, Tfra, Tpra, Tstr, Tboc (top -> bottom)
    lines = [
        fmt(tocc_order, flip_tocc),
        fmt(tfra_order, flip_tfra),
        fmt(tpra, flip_tpra),
        fmt(tstr_order, flip_tstr),
        fmt(tboc_order, flip_tboc),
    ]
    with open(f"{base}/seqids", "w") as f:
        f.write("\n".join(lines) + "\n")

    for name, chroms, flip in [
        ("Tocc", tocc_order, flip_tocc),
        ("Tfra", tfra_order, flip_tfra),
        ("Tpra", tpra, flip_tpra),
        ("Tstr", tstr_order, flip_tstr),
        ("Tboc", tboc_order, flip_tboc),
    ]:
        print(name + ":", fmt(chroms, flip))


if __name__ == "__main__":
    main()
