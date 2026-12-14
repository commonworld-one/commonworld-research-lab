"""m = 52: which 9-subsets K of Z/13 \\ {0} survive the pointwise tightness equations?

Setup. valid 13 52 s with tight counts. A = sources 52 s 13 is a full coset a + H (H = <13>).
Then s = A u B with |B| = 9 and the nine notes of B in nine distinct cosets != a mod 13.
Shift K = { (x - a) mod 13 : x in B } subset Z/13, 0 not in K, |K| = 9.
c_i = 1 if i in K.

For j != 0 in Z/13 the four lifts t = j + 13k (k<4) all have r 52 s t = 3 (13 does not divide t),
so sum_k r = 12. Counting ordered pairs with y - x = t by coset:
  sum_k r 52 s (j+13k) = 4*c_j + 4*c_(-j) + e_j,   e_j = #{i in K : (i+j) mod 13 in K}.
So the constraint is the pointwise identity
  4*c_j + 4*c_(-j) + e_j = 12   for every j != 0   (in the residue 1..12).
"""
import itertools

P = 13

def e(K, j):
    return sum(1 for i in K if (i + j) % P in K)

def terms(K):
    return [(j, 4 * (j in K) + 4 * ((-j) % P in K) + e(K, j)) for j in range(1, P)]

survivors = []
total = 0
for K in itertools.combinations(range(1, P), 9):
    total += 1
    Ks = set(K)
    if all(t == 12 for _, t in terms(Ks)):
        survivors.append(K)
print("9-subsets of Z/13\\{0}:", total, " surviving the pointwise equations:", len(survivors))
for K in survivors:
    print("  K =", K, " terms:", terms(set(K)))

# also: the weaker system sum >= 13 anywhere (i.e. any j with the term >= 13)
bad = 0
for K in itertools.combinations(range(1, P), 9):
    Ks = set(K)
    if any(t >= 13 for _, t in terms(Ks)):
        bad += 1
print("sets with some j and term >= 13:", bad)

# Which j's can be the contradiction witness (4c + 4c_- + e >= 13) for every K?
witness_ok = {}
for K in itertools.combinations(range(1, P), 9):
    Ks = set(K)
    ws = [j for j, t in terms(Ks) if t >= 13]
    witness_ok[K] = ws
print("sets with no witness:", sum(1 for v in witness_ok.values() if not v))
print("min witness count:", min(len(v) for v in witness_ok.values()))

# distribution of the equation values
from collections import Counter
cnt = Counter()
for K in itertools.combinations(range(1, P), 9):
    Ks = set(K)
    cnt[tuple(sorted(t for _, t in terms(Ks)))] += 1
for k, v in sorted(cnt.items(), key=lambda z: -z[1])[:8]:
    print(v, k[:6], "...")
