"""
Rename Ensembl peptide FASTA headers from protein IDs (ENSxxxP) to transcript IDs (ENSxxxT).
Reads `transcript:ENSxxxT....N` field from the header description.
Output keeps the version suffix (e.g., ENSJGLT00000000002.1) so it matches the GFF mRNA ID
after we strip the `transcript:` prefix there.
"""
import re
import sys

inp, outp = sys.argv[1], sys.argv[2]
pat = re.compile(r"transcript:(\S+)")

renamed = 0
skipped = 0
with open(inp) as fin, open(outp, "w") as fout:
    for line in fin:
        if line.startswith(">"):
            m = pat.search(line)
            if m:
                fout.write(f">{m.group(1)}\n")
                renamed += 1
            else:
                fout.write(line)
                skipped += 1
        else:
            fout.write(line)

print(f"renamed={renamed} skipped_no_transcript_tag={skipped}", file=sys.stderr)
