"""10-species seqids reorder/flip generator for Figure 5.

Species tree tip order (top -> bottom), pinning Tpra at the bottom:
    Medi, Tdub, Tocc, TrepA, TrepB, Tfra, Tsub, Tboc, Tstr, Tpra

Each species' chromosomes are ordered against the species immediately
*below* in the figure (closer to Tpra) using majority-partner orthology
from adjacent-pair anchors files. Flip state propagates through the chain:
    flip_T = flip_R XOR (corr < 0)
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from reorder_seqids import reorder_with_flip, fmt  # reuse helpers


def read_chroms(lens_path):
    with open(lens_path) as f:
        return [line.split()[0] for line in f if line.strip()]


def main():
    base = HERE
    lens_dir = os.path.abspath(os.path.join(HERE, "..", "00_input"))

    # Top -> bottom species tree order. Tpra is pinned.
    order = ["Medi", "Tdub", "Tocc", "TrepA", "TrepB",
             "Tfra", "Tsub", "Tboc", "Tstr", "Tpra"]

    chroms = {sp: read_chroms(os.path.join(lens_dir, sp + ".lens"))
              for sp in order}

    # Anchors: target.ref (target = higher in figure, ref = immediately below).
    # Col 1 of each anchors file is the target (upper species), col 2 is ref.
    chain = [
        ("Medi",  "Tdub"),
        ("Tdub",  "Tocc"),
        ("Tocc",  "TrepA"),
        ("TrepA", "TrepB"),
        ("TrepB", "Tfra"),
        ("Tfra",  "Tsub"),
        ("Tsub",  "Tboc"),
        ("Tboc",  "Tstr"),
        ("Tstr",  "Tpra"),
    ]

    current_order = {"Tpra": list(chroms["Tpra"])}
    current_flip = {"Tpra": {c: False for c in chroms["Tpra"]}}

    # Walk up from Tpra to Medi
    for target, ref in reversed(chain):
        anchors = os.path.join(base, f"{target}.{ref}.anchors")
        if not os.path.exists(anchors):
            raise SystemExit(f"Missing anchors: {anchors}")
        target_order, target_flip = reorder_with_flip(
            chroms[target], anchors,
            target_bed=os.path.join(base, target + ".bed"),
            ref_bed=os.path.join(base, ref + ".bed"),
            ref_order=current_order[ref],
            ref_flip=current_flip[ref],
            target_is_col1=True,
        )
        current_order[target] = target_order
        current_flip[target] = target_flip

    with open(os.path.join(base, "seqids"), "w") as fh:
        for sp in order:
            fh.write(fmt(current_order[sp], current_flip[sp]) + "\n")

    for sp in order:
        print(f"{sp:6s}: {fmt(current_order[sp], current_flip[sp])}")


if __name__ == "__main__":
    main()
