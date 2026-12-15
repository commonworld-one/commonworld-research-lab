// dfs_exact — exhaustive enumeration of all (g+b)-note rulers in Z/mZ, with node accounting.
//
// Second, independent decision method (the first is the CNF of sat_exact.py): depth-first over all
// note sets containing 0, pruning only branches that are provably dead (multiplicities only grow,
// so a shift already past the cap kills the whole subtree).
//
// Symmetries used, both documented, both exact:
//   * translation: "0 in S" costs no generality because r(t) depends only on differences;
//   * reflection (--refl): x -> -x is an automorphism, so the smallest nonzero note may be taken
//     in the lower half {1..floor(m/2)} (if all notes exceed m/2, the mirror puts them below).
//
// Coverage is printed, not asserted: nodes visited, complete sets tested, cap prunes fired.  A run
// ending in found=0 is an exhaustive refutation of that modulus over that enumerated space.
//
// usage: dfs_exact g b m [--soft] [--refl] [--prefix a,b] [--progress N]
// exit:  0 = nothing found (UNSAT), 1 = found and printed, 2 = usage
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <algorithm>
#include <chrono>
using namespace std;

static int m, n, g;
static bool soft, refl;
static vector<int> cnt;
static vector<char> inS;
static vector<int> chosen;
// Rollback buffers, one slice per recursion depth: a call must not clobber its caller's list, so a
// single shared buffer would roll back the child's shifts. Each slice holds two entries per existing
// note, i.e. 2 (n - 1) at the deepest level; the slices are sized from the cell in main.
static vector<int> touchedPool;
static size_t touchedStride = 0;
static long long nodes = 0, leaves = 0, prunedCnt = 0, progress = 0;
static bool found = false;
static bool countOnly = false;
static long long validSets = 0;
static chrono::steady_clock::time_point t0;

// The soft rule lets a shift carry g+1 sources only when that source set is invariant under +t, i.e.
// when it is a union of orbits of x -> x+t.  Every such orbit has size ord(t), so ord(t) | g+1 and
// hence (g+1) t = 0 (mod m).  On every other shift the cap stays g, which is what makes this an
// exact relaxation rather than a bigger search.
static inline int capOf(int t) {
  if (!soft) return g;
  return ((g + 1) * t) % m == 0 ? g + 1 : g;
}

static bool closedOk(int t) {
  for (int x = 0; x < m; x++)
    if (inS[x] && inS[(x + t) % m] && !inS[(x + 2 * t) % m]) return false;
  return true;
}

static bool leafOk() {
  for (int t = 1; t < m; t++) {
    if (cnt[t] <= g) continue;
    if (!soft) return false;
    if (cnt[t] != g + 1 || !closedOk(t)) return false;
  }
  return true;
}

static void dfs(int start) {
  nodes++;
  int depth = (int)chosen.size();
  if (progress && (nodes % progress) == 0) {
    double el = chrono::duration<double>(chrono::steady_clock::now() - t0).count();
    fprintf(stderr, "  [m=%d depth=%d] nodes=%lld leaves=%lld %.1fs\n", m, depth, nodes, leaves, el);
  }
  if (depth == n) {
    leaves++;
    if (leafOk()) {
      validSets++;
      found = true;
      printf("M=%d S=", m);
      for (int i = 0; i < n; i++) printf("%d%s", chosen[i], i + 1 == n ? "" : ",");
      printf("\n");
    }
    return;
  }
  for (int x = start; x < m && (!found || countOnly); x++) {
    if (refl && depth == 1 && x > m / 2) break;
    inS[x] = 1;
    int* touched = &touchedPool[(size_t)depth * touchedStride];
    int nt = 0;
    bool ok = true;
    for (int i = 0; i < depth; i++) {
      int y = chosen[i];
      int d1 = (x - y + m) % m, d2 = (y - x + m) % m;
      cnt[d1]++; cnt[d2]++;
      touched[nt++] = d1; touched[nt++] = d2;
      if (cnt[d1] > capOf(d1) || cnt[d2] > capOf(d2)) ok = false;
    }
    if (ok) { chosen.push_back(x); dfs(x + 1); chosen.pop_back(); }
    else prunedCnt++;
    for (int i = 0; i < nt; i++) cnt[touched[i]]--;
    inS[x] = 0;
  }
}

int main(int argc, char** argv) {
  if (argc < 4) { fprintf(stderr, "usage: %s g b m [--soft] [--refl] [--prefix a,b] [--progress N]\n", argv[0]); return 2; }
  g = atoi(argv[1]); int b = atoi(argv[2]); m = atoi(argv[3]);
  n = g + b;
  vector<int> prefix = {0};
  for (int i = 4; i < argc; i++) {
    if (!strcmp(argv[i], "--soft")) soft = true;
    else if (!strcmp(argv[i], "--refl")) refl = true;
    else if (!strcmp(argv[i], "--prefix") && i + 1 < argc) {
      prefix.clear();
      char buf[512]; snprintf(buf, sizeof buf, "%s", argv[++i]);
      for (char* p = strtok(buf, ","); p; p = strtok(nullptr, ",")) prefix.push_back(atoi(p));
    } else if (!strcmp(argv[i], "--progress") && i + 1 < argc) progress = atoll(argv[++i]);
    else if (!strcmp(argv[i], "--count")) countOnly = true;
  }
  t0 = chrono::steady_clock::now();
  cnt.assign(m, 0);
  inS.assign(m, 0);
  touchedStride = 2 * (size_t)n + 2;
  touchedPool.assign((size_t)n * touchedStride, 0);
  sort(prefix.begin(), prefix.end());
  for (int x : prefix) {
    if (x < 0 || x >= m || inS[x]) { fprintf(stderr, "bad prefix\n"); return 2; }
    for (int y : chosen) { cnt[(x - y + m) % m]++; cnt[(y - x + m) % m]++; }
    inS[x] = 1; chosen.push_back(x);
  }
  dfs(prefix.back() + 1);
  double el = chrono::duration<double>(chrono::steady_clock::now() - t0).count();
  printf("RESULT m=%d g=%d n=%d rule=%s refl=%d prefix=%s found=%d nodes=%lld leaves=%lld "
         "cap_prunes=%lld seconds=%.2f\n", m, g, n, soft ? "soft" : "strict", (int)refl,
         [&]{ static char b2[256]; int o = 0; for (size_t i = 0; i < prefix.size(); i++)
                o += snprintf(b2 + o, sizeof b2 - o, i ? ",%d" : "%d", prefix[i]); return b2; }(),
         (int)found, nodes, leaves, prunedCnt, el);
  printf("COUNT valid_sets=%lld\n", validSets);
  return found ? 1 : 0;
}
