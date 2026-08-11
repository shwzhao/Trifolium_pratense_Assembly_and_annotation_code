#!/usr/bin/env bash

awk '
BEGIN {
    IGNORECASE = 1          # N / n 不区分大小写
}

# 处理 header 行
/^>/ {
    if (seq != "") {
        split_and_print(header, seq)
    }
    header = $0
    seq = ""
    next
}

# 处理序列行
{
    gsub(/\r/, "", $0)      # 去除 Windows 回车符
    seq = seq $0
}

# 文件结束时处理最后一条序列
END {
    if (seq != "") {
        split_and_print(header, seq)
    }
}

# 函数：按连续 ≥2 个 N 切分序列
function split_and_print(h, s, parts, n, i) {
    n = split(s, parts, /N{2,}/)

    # 没有 gap，直接输出
    if (n == 1) {
        print h
        print parts[1]
        return
    }

    # 有 gap，输出 contig
    for (i = 1; i <= n; i++) {
        if (length(parts[i]) > 0) {
            printf "%s_contig%d\n%s\n", h, i, parts[i]
        }
    }
}
' "$1"
