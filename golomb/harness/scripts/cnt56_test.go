package main

import "testing"

func TestClosureAtLeaf(t *testing.T) {
	old := soft
	defer func() { soft = old }()
	soft = true
	if checkLeaf([]int{0, 1, 14, 15, 28, 29}) {
		t.Fatal("a four-source shift without closure must not pass")
	}
	if !checkLeaf([]int{0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40}) {
		t.Fatal("the recorded ruler must pass")
	}
}
