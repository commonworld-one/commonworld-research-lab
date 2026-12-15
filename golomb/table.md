# Smallest moduli — after the third pass

`strict` = Gupta–O'Bryant problem 6; `soft` = the `below_56` rule (an invariant `(g+1)`-set of
sources is allowed). `lower` says how everything below the value was closed: `counting` = the
kernel bound of `lean/ModularGolomb/Counting.lean`, `search` = complete enumeration
(`dfs_exact`, node counts in `logs/`), `BRC` = Bruck–Ryser–Chowla.
| (4,7) | 11 | strict | 30 | counting + search for 29 | {0, 5, 10, 11, 13, 19, 21, 22, 23, 25, 26} |
| (4,7) | 11 | soft | 30 | counting + search for 29 | {0, 5, 10, 11, 13, 19, 21, 22, 23, 25, 26} |

| cell | notes | rule | smallest m | lower | witness |
|---|---:|---|---:|---|---|
| (2,3) | 5 | strict | 11 | counting | {0, 1, 2, 4, 7} |
| (2,3) | 5 | soft | 11 | counting | {0, 1, 2, 4, 7} |
| (2,4) | 6 | strict | 18 | counting + search for 16, 17 | {0, 1, 2, 4, 7, 12} |
| (2,4) | 6 | soft | 18 | counting + search for 15, 16, 17 | {0, 1, 2, 4, 7, 12} |
| (2,5) | 7 | strict | 24 | counting + search for 22, 23 | {0, 1, 2, 4, 7, 15, 19} |
| (3,3) | 6 | strict | 11 | counting | {0, 1, 2, 4, 5, 7} |
| (3,3) | 6 | soft | 11 | counting | {0, 1, 2, 4, 5, 7} |
| (3,4) | 7 | strict | 15 | counting | {0, 1, 2, 4, 5, 8, 10} |
| (3,4) | 7 | soft | 15 | counting | {0, 1, 2, 4, 5, 8, 10} |
| (3,5) | 8 | soft | 20 | counting | {0, 2, 3, 5, 9, 10, 11, 15} |
| (3,5) | 8 | strict | 21 | counting + search for 20 | {0, 1, 2, 3, 5, 8, 12, 16} |
| (3,6) | 9 | soft | 24 | counting | {0, 6, 7, 12, 16, 18, 20, 21, 23} |
| (3,6) | 9 | strict | 26 | counting + search for 25 | {0, 1, 3, 6, 7, 8, 11, 15, 17} |
| (3,7) | 10 | soft | 32 | counting + search for 31 | {0, 4, 11, 12, 20, 22, 26, 28, 29, 31} |
| (3,7) | 10 | strict | 33 | counting + search for 31, 32 | {0, 3, 5, 8, 9, 12, 16, 26, 27, 28} |
| (4,4) | 8 | strict | 15 | counting | {0, 3, 4, 6, 8, 9, 10, 11} |
| (4,4) | 8 | soft | 15 | counting | {0, 1, 3, 5, 6, 7, 8, 12} |
| (4,5) | 9 | strict | 19 | counting | {0, 2, 4, 9, 10, 13, 16, 17, 18} |
| (4,5) | 9 | soft | 19 | counting | {0, 1, 2, 3, 5, 7, 12, 13, 16} |
| (4,6) | 10 | strict | 24 | counting | {0, 1, 4, 5, 7, 10, 11, 12, 20, 22} |
| (4,6) | 10 | soft | 24 | counting | {0, 1, 2, 4, 5, 8, 10, 12, 13, 19} |
| (5,4) | 9 | strict | 16 | counting | {0, 1, 3, 4, 5, 6, 7, 10, 12} |
| (5,5) | 10 | strict | 19 | counting + search for 18 | {0, 2, 3, 4, 5, 8, 9, 11, 12, 17} |
| (5,5) | 10 | soft | 19 | counting + search for 18 | {0, 2, 3, 4, 5, 8, 9, 11, 12, 17} |
| (5,4) | 9 | soft | 16 | counting + search for 15 | {0, 1, 2, 4, 5, 6, 8, 9, 11} |
| (3,8) | 11 | strict | 40 | counting + search for 38, 39 | {0, 3, 10, 12, 14, 19, 20, 21, 24, 25, 37} |
| (3,8) | 11 | soft | 40 | counting + search for 38, 39 | {0, 4, 5, 8, 18, 19, 21, 28, 34, 36, 39} |
| (3,10) | 13 | strict | 56 | counting + BRC (53) + search (54, 55) | {0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40} |
| (3,10) | 13 | soft | 56 | counting + BRC (53) + search (54, 55) | {0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40} |
