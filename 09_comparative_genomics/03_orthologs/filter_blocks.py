"""
Filter WGDI synteny blocks for orthologous pairs (ks_median <= cutoff, block length >= min-length)
and emit:
  - filtered .collinearity  (WGDI format, only kept blocks)
  - .anchors                (JCVI format: gene1<TAB>gene2<TAB>score, "###" between blocks)
  - .ks_filter.csv          (summary of kept blocks)
"""
import argparse
import csv
import re
import sys

ALIGN_RE = re.compile(r"^# Alignment (\d+):")


def load_kept_block_ids(kspeaks_csv: str, ks_max: float, min_length: int) -> dict[int, dict]:
    kept = {}
    with open(kspeaks_csv) as f:
        rd = csv.DictReader(f)
        for r in rd:
            try:
                ks = float(r["ks_median"])
                n = int(r["length"])
            except (ValueError, KeyError):
                continue
            if ks <= 0 or ks > ks_max:
                continue
            if n < min_length:
                continue
            kept[int(r["id"])] = r
    return kept


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--collinearity", required=True)
    ap.add_argument("--kspeaks", required=True)
    ap.add_argument("--ks-max", type=float, default=0.4)
    ap.add_argument("--min-length", type=int, default=5)
    ap.add_argument("--out-collinearity", required=True)
    ap.add_argument("--out-anchors", required=True)
    ap.add_argument("--out-summary", required=True)
    args = ap.parse_args()

    kept = load_kept_block_ids(args.kspeaks, args.ks_max, args.min_length)
    if not kept:
        sys.exit("no blocks passed filter")

    # Walk collinearity file, emit kept blocks to both .collinearity and .anchors
    kept_pairs = 0
    kept_blocks = 0
    current_id = None
    current_keep = False

    with open(args.collinearity) as fin, \
         open(args.out_collinearity, "w") as fcol, \
         open(args.out_anchors, "w") as fanc:
        for line in fin:
            m = ALIGN_RE.match(line)
            if m:
                current_id = int(m.group(1))
                current_keep = current_id in kept
                if current_keep:
                    if kept_blocks > 0:
                        fanc.write("###\n")
                    kept_blocks += 1
                    fcol.write(line)
                continue
            if current_keep and line.strip() and not line.startswith("#"):
                # block line: "gene1 order1 gene2 order2 strand"
                parts = line.split()
                if len(parts) >= 4:
                    g1, g2 = parts[0], parts[2]
                    fcol.write(line)
                    fanc.write(f"{g1}\t{g2}\t100\n")
                    kept_pairs += 1

    # Summary CSV
    summary_cols = ["id", "chr1", "chr2", "length", "ks_median", "pvalue"]
    with open(args.out_summary, "w") as fs:
        fs.write(",".join(summary_cols) + "\n")
        for bid in sorted(kept):
            r = kept[bid]
            fs.write(",".join(str(r.get(c, "")) for c in summary_cols) + "\n")

    print(f"[ok] kept {kept_blocks} blocks, {kept_pairs} gene pairs "
          f"(ks<={args.ks_max}, length>={args.min_length})")


if __name__ == "__main__":
    main()
