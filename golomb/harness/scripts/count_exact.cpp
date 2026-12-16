// count_exact — exact enumeration of all (g+b)-note rulers in Z/mZ, counting (not deciding).
//
// Differs from dfs_exact in three ways that matter for a *count*:
//   * it never stops at the first hit (`--count` in dfs_exact re-entered the loop but still kept the
//     `found` bookkeeping); here every leaf of the pruned tree is visited;
//   * notes are enumerated in strictly increasing order, so for a new note x and an existing note y
//     the two shifts are x-y and m-(x-y) with no modular arithmetic in the inner loop;
//   * it prints a per-depth histogram of where the search died, which is what a covering lemma has
//     to reproduce, and can dump every solution found.
//
// Symmetries, both exact, both off by default so that the output is "all sets":
//   * translation: `--zero` restricts to sets containing 0 (every set has exactly n translates);
//   * reflection: `--refl` additionally restricts the smallest nonzero note to 1..floor(m/2).
// The relation between the two counts is derived in count_orbits.py, not assumed here.
//
// usage: count_exact g b m [--soft] [--zero] [--refl] [--prefix a,b] [--dump FILE] [--progress N]
//   the arrays are sized from m and n; the run refuses m <= 0, n > m, and n > 255 (a per-shift
//   multiplicity in an unsigned char) instead of writing past a fixed bound.
// exit:  0 = finished (count printed), 2 = usage
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <algorithm>
#include <chrono>
using namespace std;

static int m, n, g;
static bool soft, refl, zero;
// The per-shift arrays are sized from the modulus in main (they were fixed at 256, which a cell with
// m > 256 wrote past before enumeration even started). `cnt` is unsigned char, so a multiplicity must
// fit in 255: that is the one bound checked up front rather than discovered by corrupting memory.
static vector<unsigned char> cnt;
static vector<int> capof;
static vector<char> inS;
static vector<int> chosen;
static long long nodes = 0, leaves = 0, prunes = 0, validSets = 0, progress = 0;
static vector<long long> depthPrune, depthNode;
static FILE* dump = nullptr;
static chrono::steady_clock::time_point t0;

static inline bool closedOk(int t) {
  for (int x = 0; x < m; x++)
    if (inS[x] && inS[(x + t) % m] && !inS[(x + 2 * t) % m]) return false;
  return true;
}

// Rollback buffers, one slice per recursion depth (a call must not clobber its caller's list, or the
// rollback undoes the child's shifts). Each slice holds two entries per existing note; sized in main.
static vector<int> touchedPool;
static size_t touchedStride = 0;

static bool leafOk() {
  for (int t = 1; t < m; t++) {
    if (cnt[t] <= g) continue;
    if (!soft) return false;
    if (cnt[t] != g + 1 || !closedOk(t)) return false;
  }
  return true;
}

static void emit(int depth) {
  validSets++;
  if (!dump) return;
  fprintf(dump, "M=%d S=", m);
  for (int i = 0; i < n; i++) fprintf(dump, "%d%s", chosen[i], i + 1 == n ? "" : ",");
  fprintf(dump, "\n");
}

// exact count of what a *27-branch* split would be — here we only split by prefix, see sweep_count.sh
static void dfs(int start, int depth) {
  nodes++;
  depthNode[depth]++;
  if (progress && (nodes % progress) == 0) {
    double el = chrono::duration<double>(chrono::steady_clock::now() - t0).count();
    fprintf(stderr, "  [m=%d d=%d] nodes=%lld valid=%lld %.1fs\n", m, depth, nodes, validSets, el);
  }
  if (depth == n) {
    leaves++;
    if (leafOk()) emit(depth);
    return;
  }
  for (int x = start; x < m; x++) {
    if (refl && depth == 1 && x > m / 2) break;
    int* touched = &touchedPool[(size_t)depth * touchedStride];
    int nt = 0;
    bool ok = true;
    // notes are increasing, so shifts are x-y and m-(x-y), both in 1..m-1
    for (int i = 0; i < depth; i++) {
      int d = x - chosen[i];
      int t1 = d, t2 = m - d;
      if (++cnt[t1] > capof[t1]) ok = false;
      if (++cnt[t2] > capof[t2]) ok = false;
      touched[nt++] = t1;
      touched[nt++] = t2;
    }
    inS[x] = 1;
    chosen[depth] = x;
    if (ok) dfs(x + 1, depth + 1);
    else { prunes++; depthPrune[depth]++; }
    inS[x] = 0;
    for (int i = 0; i < nt; i++) cnt[touched[i]]--;
  }
}

int main(int argc, char** argv) {
  if (argc < 4) {
    fprintf(stderr, "usage: %s g b m [--soft] [--zero] [--refl] [--prefix a,b] [--dump F] [--progress N]\n",
            argv[0]);
    return 2;
  }
  g = atoi(argv[1]);
  int b = atoi(argv[2]);
  m = atoi(argv[3]);
  const long long notes = static_cast<long long>(g) + b;
  if (g <= 0 || b < 0 || notes > 255) {
    fprintf(stderr, "count_exact: need positive g, nonnegative b, and at most 255 notes\n");
    return 2;
  }
  n = static_cast<int>(notes);
  vector<int> prefix;
  for (int i = 4; i < argc; i++) {
    if (!strcmp(argv[i], "--soft")) soft = true;
    else if (!strcmp(argv[i], "--refl")) refl = true;
    else if (!strcmp(argv[i], "--zero")) zero = true;
    else if (!strcmp(argv[i], "--prefix") && i + 1 < argc) {
      char buf[512];
      snprintf(buf, sizeof buf, "%s", argv[++i]);
      for (char* p = strtok(buf, ","); p; p = strtok(nullptr, ",")) prefix.push_back(atoi(p));
    } else if (!strcmp(argv[i], "--dump") && i + 1 < argc) {
      dump = fopen(argv[++i], "w");
      if (!dump) { fprintf(stderr, "cannot open dump file\n"); return 2; }
    } else if (!strcmp(argv[i], "--progress") && i + 1 < argc) progress = atoll(argv[++i]);
  }
  if (m <= 0) { fprintf(stderr, "count_exact: the modulus must be positive\n"); return 2; }
  if (n > m) { fprintf(stderr, "count_exact: %d notes do not fit in Z/%d\n", n, m); return 2; }
  if (zero) {
    if (prefix.empty()) prefix.push_back(0);
    else if (std::find(prefix.begin(), prefix.end(), 0) == prefix.end()) {
      fprintf(stderr, "--zero contradicts --prefix: the prefix does not contain 0\n");
      return 2;
    }
  }
  if (prefix.size() > static_cast<size_t>(n)) {
    fprintf(stderr, "count_exact: prefix has more entries than the target note count\n");
    return 2;
  }
  t0 = chrono::steady_clock::now();
  touchedStride = 2 * (size_t)n + 2;
  touchedPool.assign((size_t)n * touchedStride, 0);
  cnt.assign(m, 0);
  capof.assign(m, 0);
  inS.assign(m, 0);
  chosen.assign(n, 0);
  depthPrune.assign(n + 1, 0);
  depthNode.assign(n + 1, 0);
  for (int t = 0; t < m; t++) capof[t] = g;
  if (soft)
    for (int t = 1; t < m; t++) if (((g + 1LL) * t) % m == 0) capof[t] = g + 1;
  sort(prefix.begin(), prefix.end());
  for (size_t i = 0; i < prefix.size(); i++) {
    int x = prefix[i];
    if (x < 0 || x >= m || inS[x]) { fprintf(stderr, "bad prefix\n"); return 2; }
    for (size_t j = 0; j < i; j++) {
      int d = x - prefix[j];
      cnt[d]++;
      cnt[m - d]++;
    }
    inS[x] = 1;
    chosen[i] = x;
  }
  int depth0 = (int)prefix.size();
  int start = depth0 ? prefix.back() + 1 : 0;
  dfs(start, depth0);
  double el = chrono::duration<double>(chrono::steady_clock::now() - t0).count();
  if (dump) fclose(dump);
  printf("RESULT m=%d g=%d n=%d rule=%s refl=%d nodes=%lld leaves=%lld cap_prunes=%lld "
         "seconds=%.2f\n", m, g, n, soft ? "soft" : "strict", (int)refl, nodes, leaves, prunes, el);
  printf("COUNT valid_sets=%lld\n", validSets);
  printf("PRUNES");
  for (int d = 0; d < n; d++) printf(" %d:%lld/%lld", d, depthPrune[d], depthNode[d]);
  printf("\n");
  return 0;
}
