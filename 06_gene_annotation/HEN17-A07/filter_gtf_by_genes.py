import sys

def filter_gtf(gene_file, gtf_file, output_file):
    # 读取通过过滤的基因 ID
    passed = set()
    with open(gene_file) as f:
        for line in f:
            passed.add(line.strip())

    current_gene = None
    with open(gtf_file) as fin, open(output_file, 'w') as fout:
        for line in fin:
            if line.startswith('#'):
                fout.write(line)
                continue
            fields = line.strip().split('\t')
            if len(fields) < 9:
                continue
            feature = fields[2]
            attr = fields[8]

            if feature == 'gene':
                gene_id = attr.strip()
                if gene_id in passed:
                    current_gene = gene_id
                    fout.write(line)
                else:
                    current_gene = None
            elif current_gene is not None:
                fout.write(line)

if __name__ == '__main__':
    if len(sys.argv) != 4:
        print("Usage: python3 filter_gtf_by_genes.py <gene_list> <input.gtf> <output.gtf>")
        print("  gene_list: one gene ID per line")
        sys.exit(1)

    gene_file = sys.argv[1]
    gtf_file = sys.argv[2]
    output_file = sys.argv[3]

    filter_gtf(gene_file, gtf_file, output_file)
    print("Done!")
