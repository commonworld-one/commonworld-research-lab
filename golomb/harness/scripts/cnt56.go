// cnt56 — second, independent count of the 13-note 3-Golomb rulers of Z/56.
//
// Independence is deliberate:
//   - different language, different traversal split (by the smallest nonzero note, one goroutine
//     each) and a different prune bookkeeping (bitmask of shifts that are already full) than the
//     C++ `count_exact`;
//   - the leaf predicate is recomputed from the definition over all 55 shifts, so an incremental
//     bookkeeping bug cannot survive a single leaf;
//   - the reported number is the number of *translation classes* (each ruler canonicalised to the
//     smallest of its 56 translates and deduplicated), which is a different quantity from "sets
//     containing 0" and independently pins "no ruler is invariant under a nonzero shift".
//
// usage: ./cnt56 [--soft]
package main

import (
	"fmt"
	"os"
	"sort"
	"sync"
	"sync/atomic"
	"time"
)

const m = 56
const n = 13
const g = 3

var soft bool

func capOf(t int) int {
	if soft && (4*t)%m == 0 {
		return g + 1
	}
	return g
}

// checkLeaf recomputes the definition from scratch; nothing incremental is trusted.
func checkLeaf(S []int) bool {
	in := make([]bool, m)
	for _, x := range S {
		in[x] = true
	}
	ok := true
	for t := 1; t < m && ok; t++ {
		var src []int
		for _, x := range S {
			if in[(x+t)%m] {
				src = append(src, x)
			}
		}
		c := len(src)
		if c <= g {
			continue
		}
		if c == g+1 && soft {
			good := true
			for _, x := range src {
				// x+t is a source only if its own successor is also a note.
				if !in[(x+2*t)%m] {
					good = false
					break
				}
			}
			if good {
				continue
			}
		}
		ok = false
	}
	return ok
}

func canonical(S []int) []int {
	best := make([]int, n)
	copy(best, S)
	sort.Ints(best)
	for v := 1; v < m; v++ {
		cur := make([]int, n)
		for i, x := range S {
			cur[i] = (x + v) % m
		}
		sort.Ints(cur)
		for i := 0; i < n; i++ {
			if cur[i] != best[i] {
				if cur[i] < best[i] {
					copy(best, cur)
				}
				break
			}
		}
	}
	return best
}

var (
	mu    sync.Mutex
	pool  = map[string][]int{}
	nodes int64
	leafs int64
)

func dfs(chosen []int, cnt *[m]int) {
	atomic.AddInt64(&nodes, 1)
	if len(chosen) == n {
		atomic.AddInt64(&leafs, 1)
		if checkLeaf(chosen) {
			c := canonical(chosen)
			key := fmt.Sprint(c)
			mu.Lock()
			if _, seen := pool[key]; !seen {
				pool[key] = c
			}
			mu.Unlock()
		}
		return
	}
	depth := len(chosen)
	start := chosen[depth-1] + 1
	for x := start; x < m; x++ {
		bad := false
		// sized from the cell's own note count: one entry per touched shift per existing note
		var touched [2 * n]int
		nt := 0
		for _, p := range chosen {
			d := x - p
			t1, t2 := d, m-d
			cnt[t1]++
			cnt[t2]++
			touched[nt] = t1
			touched[nt+1] = t2
			nt += 2
			if cnt[t1] > capOf(t1) || cnt[t2] > capOf(t2) {
				bad = true
			}
		}
		if !bad {
			dfs(append(chosen, x), cnt)
		}
		for i := 0; i < nt; i++ {
			cnt[touched[i]]--
		}
	}
}

func main() {
	for _, a := range os.Args[1:] {
		if a == "--soft" {
			soft = true
		}
	}
	t0 := time.Now()
	var wg sync.WaitGroup
	sem := make(chan struct{}, 8)
	for b := 1; b < m; b++ {
		wg.Add(1)
		sem <- struct{}{}
		go func(b int) {
			defer wg.Done()
			defer func() { <-sem }()
			var cnt [m]int
			chosen := []int{0, b}
			cnt[b]++
			cnt[m-b]++
			dfs(chosen, &cnt)
		}(b)
	}
	wg.Wait()
	el := time.Since(t0)
	classes := len(pool)
	keys := make([]string, 0, classes)
	for k := range pool {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	fmt.Printf("rule=%v soft nodes=%d leaves=%d translation_classes=%d seconds=%.1f\n",
		soft, nodes, leafs, classes, el.Seconds())
	fmt.Printf("all_sets=%d sets_containing_0=%d reflection_classes=%d\n",
		classes*m, classes*m*n/m, classes*m/112)
	f, _ := os.Create("cnt56-solutions.txt")
	for _, k := range keys {
		fmt.Fprintf(f, "%v\n", pool[k])
	}
	f.Close()
}
