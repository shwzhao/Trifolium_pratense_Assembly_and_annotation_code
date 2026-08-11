"""11-species seqids reorder: species tree with Tdub split into Tdub_A / Tdub_B.

Top -> bottom: Medi, Tdub_A, Tdub_B, Tocc, TrepA, TrepB, Tfra, Tsub, Tboc, Tstr, Tpra
(Tpra pinned at bottom)
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from reorder_seqids import reorder_with_flip, fmt


def read_chroms(lens_path):
    with open(lens_path) as f:
        return [line.split()[0] for line in f if line.strip()]


def main():
    base = HERE
    lens_dir = os.path.abspath(os.path.join(HERE, "..", "00_input"))
    order = ["Medi", "Tdub_A", "Tdub_B", "Tocc", "TrepA", "TrepB",
             "Tfra", "Tsub", "Tboc", "Tstr", "Tpra"]
    chroms = {sp: read_chroms(os.path.join(lens_dir, sp + ".lens")) for sp in order}

    chain = [
        ("Medi",   "Tdub_A"),
        ("Tdub_A", "Tdub_B"),
        ("Tdub_B", "Tocc"),
        ("Tocc",   "TrepA"),
        ("TrepA",  "TrepB"),
        ("TrepB",  "Tfra"),
        ("Tfra",   "Tsub"),
        ("Tsub",   "Tboc"),
        ("Tboc",   "Tstr"),
        ("Tstr",   "Tpra"),
    ]

    cur_order = {"Tpra": list(chroms["Tpra"])}
    cur_flip = {"Tpra": {c: False for c in chroms["Tpra"]}}

    for target, ref in reversed(chain):
        anchors = os.path.join(base, f"{target}.{ref}.anchors")
        if not os.path.exists(anchors):
            raise SystemExit(f"Missing anchors: {anchors}")
        t_order, t_flip = reorder_with_flip(
            chroms[target], anchors,
            target_bed=os.path.join(base, target + ".bed"),
            ref_bed=os.path.join(base, ref + ".bed"),
            ref_order=cur_order[ref], ref_flip=cur_flip[ref],
            target_is_col1=True,
        )
        cur_order[target] = t_order
        cur_flip[target] = t_flip

    with open(os.path.join(base, "seqids"), "w") as fh:
        for sp in order:
            fh.write(fmt(cur_order[sp], cur_flip[sp]) + "\n")

    for sp in order:
        print(f"{sp:7s}: {fmt(cur_order[sp], cur_flip[sp])}")


if __name__ == "__main__":
    main()
