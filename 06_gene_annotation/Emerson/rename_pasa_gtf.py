#!/usr/bin/env python3
"""
rename_gtf.py - Gene annotation renaming and filtering tool

Usage:
    python3 rename_gtf.py [options]

Options:
    --input        Input GTF/GFF file (required)
    --output       Output file (required, format detected from extension .gtf/.gff/.gff3)
    --species      Species prefix, e.g. Tpr (required)
    --sample       Sample prefix, e.g. HEN (required)
    --chr_pattern  Regex to extract chr code from chr name
                   Default: chr(\\d+[ab]) -> extracts e.g. 1a from chr1a
    --ctg_name     Name for contigs not matching chr_pattern (default: Ctg)
    --size         Minimum protein length in aa per transcript (default: 0, no filter)
    --gap          Numbering gap between genes (default: 100)

    ID mapping is always written to <output>.idmap

Examples:
    # Basic renaming GTF -> GFF
    python3 rename_gtf.py --input braker.gtf --output renamed.gff --species Tpr --sample HEN

    # With protein length filter (keep transcripts with protein >= 50aa)
    python3 rename_gtf.py --input braker.gtf --output renamed.gff --species Tpr --sample HEN --size 50

    # PASA updated GFF input
    python3 rename_gtf.py --input pasa_updated.gff --output renamed.gff --species Tpr --sample HEN --size 50

    # Custom chromosome pattern (e.g. Chr1 -> 1)
    python3 rename_gtf.py --input braker.gtf --output renamed.gff --species Tpr --sample HEN --chr_pattern "Chr(\\d+)"

    # Custom gap and contig name
    python3 rename_gtf.py --input braker.gtf --output renamed.gff --species Tpr --sample HEN --gap 10 --ctg_name Scf
"""

import sys
import re
import argparse
from collections import defaultdict

def parse_args():
    parser = argparse.ArgumentParser(
        description='Rename and filter gene annotations in GTF/GFF format.',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__
    )
    parser.add_argument('--input', required=True, help='Input GTF or GFF file')
    parser.add_argument('--output', required=True, help='Output file (.gtf, .gff, or .gff3)')
    parser.add_argument('--species', required=True, help='Species prefix (e.g. Tpr)')
    parser.add_argument('--sample', required=True, help='Sample prefix (e.g. HEN)')
    parser.add_argument('--chr_pattern', default=r'chr(\d+[ab])',
                        help=r'Regex to extract chr code from chr name (default: chr(\d+[ab]))')
    parser.add_argument('--ctg_name', default='Ctg',
                        help='Name for contigs not matching chr_pattern (default: Ctg)')
    parser.add_argument('--size', type=int, default=0,
                        help='Minimum protein length in aa per transcript (default: 0, no filter)')
    parser.add_argument('--gap', type=int, default=100,
                        help='Numbering gap between genes (default: 100)')
    parser.add_argument('--no_comments', action='store_true',
                        help='Remove comment lines and blank lines from output (default: False)')
    return parser.parse_args()

def detect_format(filename):
    if filename.endswith('.gff') or filename.endswith('.gff3'):
        return 'gff'
    return 'gtf'

def get_attr_value(attr, key, input_format):
    if input_format == 'gff':
        m = re.search(rf'(?:^|;){key}=([^;]+)', attr)
    else:
        m = re.search(rf'{key} "?([^";]+)"?', attr)
    return m.group(1) if m else None

def infer_gene_id_from_transcript(transcript_id):
    """Infer gene_id from transcript_id by removing last .tN suffix."""
    m = re.match(r'^(.+)\.[^.]+$', transcript_id)
    return m.group(1) if m else transcript_id

def get_chr_code(chrom, chr_pattern, ctg_name):
    match = re.match(chr_pattern, chrom)
    if match:
        return match.group(1)
    return ctg_name

def replace_ids_in_comment(line, gene_id_map, transcript_id_map):
    """Replace old IDs in PASA comment lines like #PASA_UPDATE and #PROT."""
    def replace_word(match):
        word = match.group(0)
        if word in transcript_id_map:
            return transcript_id_map[word]
        if word in gene_id_map:
            return gene_id_map[word]
        return word
    pattern = re.compile(r"[^ ,;:\[\]().]+")
    return pattern.sub(replace_word, line)

def main():
    args = parse_args()

    input_format = detect_format(args.input)
    output_format = detect_format(args.output)
    map_file = args.output + '.idmap'
    do_filter = args.size > 0

    print(f"Input:    {args.input} ({input_format})")
    print(f"Output:   {args.output} ({output_format})")
    print(f"ID map:   {map_file}")
    print(f"Prefix:   {args.species}{args.sample}")
    if args.size > 0:
        print(f"Filter:   min protein length = {args.size} aa per transcript")

    # ----------------------------------------------------------------
    # 第一遍：收集所有 gene、transcript、CDS 信息
    # ----------------------------------------------------------------
    chr_genes = defaultdict(list)         # chrom -> [gene_id, ...]
    gene_chr = {}                         # gene_id -> chrom
    gene_transcripts = defaultdict(list)  # gene_id -> [transcript_id, ...]
    transcript_to_gene = {}               # transcript_id -> gene_id
    transcript_cds_len = defaultdict(int) # transcript_id -> total CDS length

    with open(args.input) as f:
        for line in f:
            if line.startswith('#'):
                continue
            fields = line.strip().split('\t')
            if len(fields) < 9:
                continue
            chrom, source, feature = fields[0], fields[1], fields[2]
            attr = fields[8]

            if feature == 'gene':
                if input_format == 'gff':
                    gene_id = get_attr_value(attr, 'ID', 'gff')
                else:
                    gene_id = attr.strip()
                if gene_id and gene_id not in gene_chr:
                    chr_genes[chrom].append(gene_id)
                    gene_chr[gene_id] = chrom

            elif feature in ('transcript', 'mRNA'):
                if input_format == 'gff':
                    transcript_id = get_attr_value(attr, 'ID', 'gff')
                    gene_id = get_attr_value(attr, 'Parent', 'gff')
                else:
                    # GTF: 第9列直接是 transcript_id
                    if feature == 'mRNA':
                        continue
                    transcript_id = attr.strip()
                    gene_id = get_attr_value(attr, 'gene_id', 'gtf')
                    if not gene_id:
                        gene_id = infer_gene_id_from_transcript(transcript_id)
                if transcript_id and gene_id:
                    if transcript_id not in gene_transcripts[gene_id]:
                        gene_transcripts[gene_id].append(transcript_id)
                    transcript_to_gene[transcript_id] = gene_id

            elif feature == 'CDS':
                if input_format == 'gff':
                    tid = get_attr_value(attr, 'transcript_id', 'gff') or \
                          get_attr_value(attr, 'Parent', 'gff')
                else:
                    tid = get_attr_value(attr, 'transcript_id', 'gtf')
                if tid:
                    try:
                        cds_len = int(fields[4]) - int(fields[3]) + 1
                        transcript_cds_len[tid] += cds_len
                    except ValueError:
                        pass

    # ----------------------------------------------------------------
    # 过滤：基因级别 - 只要有一个转录本通过就保留基因
    # ----------------------------------------------------------------
    passed_genes = set()
    for gene_id in gene_chr:
        if not do_filter:
            passed_genes.add(gene_id)
            continue
        transcripts = gene_transcripts.get(gene_id, [])
        for tid in transcripts:
            pep_len = transcript_cds_len.get(tid, 0) // 3 - 1  # subtract stop codon
            if pep_len >= args.size:
                passed_genes.add(gene_id)
                break

    filtered_genes = len(gene_chr) - len(passed_genes)
    print(f"Genes before filter: {len(gene_chr)}")
    print(f"Genes after filter:  {len(passed_genes)} ({filtered_genes} removed)")

    # ----------------------------------------------------------------
    # 生成新 gene_id 映射
    # ----------------------------------------------------------------
    gene_id_map = {}
    chr_counter = defaultdict(int)

    for chrom in sorted(chr_genes.keys()):
        chr_code = get_chr_code(chrom, args.chr_pattern, args.ctg_name)
        for gene_id in chr_genes[chrom]:
            if gene_id not in passed_genes:
                continue
            chr_counter[chr_code] += 1
            new_gene_id = f"{args.species}{args.sample}{chr_code}G{chr_counter[chr_code]*args.gap:06d}"
            gene_id_map[gene_id] = new_gene_id

    # ----------------------------------------------------------------
    # 生成新 transcript_id 映射，同时过滤短转录本
    # ----------------------------------------------------------------
    transcript_id_map = {}
    transcript_filtered = 0
    for gene_id, transcripts in gene_transcripts.items():
        if gene_id not in passed_genes:
            continue
        new_gene_id = gene_id_map[gene_id]
        valid_i = 0
        for transcript_id in transcripts:
            pep_len = transcript_cds_len.get(transcript_id, 0) // 3 - 1  # subtract stop codon
            if not do_filter or pep_len >= args.size:
                valid_i += 1
                transcript_id_map[transcript_id] = f"{new_gene_id}.{valid_i}"
            else:
                transcript_filtered += 1

    print(f"Transcripts filtered: {transcript_filtered}")

    # ----------------------------------------------------------------
    # 输出 ID 映射文件（自动生成，后缀 .idmap）
    # ----------------------------------------------------------------
    with open(map_file, 'w') as f:
        f.write("old_gene_id\tnew_gene_id\told_transcript_id\tnew_transcript_id\n")
        for old_gid, new_gid in sorted(gene_id_map.items()):
            for old_tid in gene_transcripts.get(old_gid, []):
                new_tid = transcript_id_map.get(old_tid, '')
                if new_tid:
                    f.write(f"{old_gid}\t{new_gid}\t{old_tid}\t{new_tid}\n")

    # ----------------------------------------------------------------
    # 第二遍：替换并输出
    # ----------------------------------------------------------------
    # UTR 特征列表
    UTR_FEATURES = {'five_prime_UTR', 'three_prime_UTR', 'UTR',
                    'five_prime_utr', 'three_prime_utr'}
    # 所有子特征（CDS/exon/intron 等 + UTR）
    SUB_FEATURES = {'CDS', 'exon', 'intron', 'start_codon', 'stop_codon'} | UTR_FEATURES

    feature_counters = defaultdict(lambda: defaultdict(int))

    with open(args.input) as fin, open(args.output, 'w') as fout:
        for line in fin:
            # 处理 PASA 注释行（#PASA_UPDATE, #PROT 等）
            if line.startswith('#'):
                if args.no_comments:
                    continue
                # 替换注释行中的旧 ID（仅在 ID 映射建立后）
                if gene_id_map and ('#PASA' in line or '#PROT' in line):
                    line = replace_ids_in_comment(line, gene_id_map, transcript_id_map)
                fout.write(line)
                continue

            fields = line.strip().split('\t')
            if len(fields) < 9:
                if not args.no_comments:
                    fout.write(line)
                continue

            source = fields[1]
            feature = fields[2]
            attr = fields[8]

            # GTF 输入时跳过冗余 mRNA 行
            if input_format == 'gtf' and feature == 'mRNA':
                continue

            if feature == 'gene':
                if input_format == 'gff':
                    old_id = get_attr_value(attr, 'ID', 'gff')
                else:
                    old_id = attr.strip()
                if old_id not in passed_genes:
                    continue
                new_id = gene_id_map.get(old_id, old_id)
                if output_format == 'gff':
                    # 保留 Name= 属性，替换为新 ID
                    fields[8] = f'ID={new_id};Name={new_id}'
                else:
                    fields[8] = new_id

            elif feature in ('transcript', 'mRNA'):
                if input_format == 'gff':
                    old_id = get_attr_value(attr, 'ID', 'gff')
                else:
                    old_id = attr.strip()
                if old_id not in transcript_id_map:
                    continue
                new_id = transcript_id_map[old_id]
                new_gene_id = new_id.rsplit('.', 1)[0]
                if output_format == 'gff':
                    fields[2] = 'mRNA'
                    fields[8] = f'ID={new_id};Parent={new_gene_id};Name={new_id}'
                else:
                    fields[8] = new_id

            elif feature in SUB_FEATURES:
                # CDS, exon, intron, start_codon, stop_codon, UTR 等
                if input_format == 'gff':
                    old_tid = get_attr_value(attr, 'transcript_id', 'gff') or \
                              get_attr_value(attr, 'Parent', 'gff')
                    old_gid = get_attr_value(attr, 'gene_id', 'gff')
                else:
                    old_tid = get_attr_value(attr, 'transcript_id', 'gtf')
                    old_gid = get_attr_value(attr, 'gene_id', 'gtf')

                if not old_gid and old_tid:
                    old_gid = transcript_to_gene.get(old_tid)

                if old_tid not in transcript_id_map:
                    continue

                new_tid = transcript_id_map[old_tid]
                new_gid = gene_id_map.get(old_gid, old_gid) if old_gid else None

                if output_format == 'gff':
                    feature_counters[new_tid][feature] += 1
                    count = feature_counters[new_tid][feature]
                    feature_id = f'{new_tid}.{feature}{count}'
                    fields[8] = f'ID={feature_id};Parent={new_tid}'
                    if new_gid:
                        fields[8] += f';gene_id={new_gid};transcript_id={new_tid}'
                else:
                    if old_tid and new_tid:
                        attr = re.sub(
                            rf'transcript_id "?{re.escape(old_tid)}"?',
                            f'transcript_id "{new_tid}"', attr)
                    if old_gid and new_gid:
                        attr = re.sub(
                            rf'gene_id "?{re.escape(old_gid)}"?',
                            f'gene_id "{new_gid}"', attr)
                    fields[8] = attr

            else:
                # 未知特征类型，直接跳过
                continue

            fout.write('\t'.join(fields) + '\n')

    # ----------------------------------------------------------------
    # 排序输出文件：按染色体、起始位置排序
    # ----------------------------------------------------------------
    print(f"Sorting output by chromosome and position...")

    # 读取所有行，分离注释行和数据行
    comments = []
    data_lines = []
    with open(args.output) as f:
        for line in f:
            if line.startswith('#') or not line.strip():
                comments.append(line)
            else:
                data_lines.append(line)

    # 按染色体名和起始坐标排序
    def sort_key(line):
        fields = line.strip().split('\t')
        if len(fields) < 5:
            return ('', 0, 0)
        chrom = fields[0]
        try:
            start = int(fields[3])
            end = int(fields[4])
        except ValueError:
            start, end = 0, 0
        return (chrom, start, end)

    data_lines.sort(key=sort_key)

    # 写回文件：注释行在前，数据行在后
    with open(args.output, 'w') as f:
        for line in comments:
            f.write(line)
        for line in data_lines:
            f.write(line)

    print(f"Done!")

if __name__ == '__main__':
    main()
