package main

import (
	"fmt"
	"iter"
	"log"
	"math"
	"os"
	"strconv"
	"strings"
)

const INF = math.MaxInt

func ParseFile(path string) []int {
	content, err := os.ReadFile(path)
	if err != nil {
		log.Fatal(err)
	}

	lines := strings.Split(strings.TrimRight(string(content), "\n"), "\n")
	nums := make([]int, len(lines))
	for i, line := range lines {
		nums[i], _ = strconv.Atoi(line)
	}

	return nums
}

func Combinations(n int) iter.Seq[[]int] {
	return func(yield func([]int) bool) {
		combo := make([]int, 0, n)
		var rec func(start, size int) bool
		rec = func(start, size int) bool {
			if len(combo) == size {
				return yield(combo)
			}
			for i := start; i < n; i++ {
				combo = append(combo, i)
				if !rec(i+1, size) {
					return false
				}
				combo = combo[:len(combo)-1]
			}
			return true
		}

		for size := 1; size <= n; size++ {
			if !rec(0, size) {
				return
			}
		}
	}
}

func CanDivide(items []int, used []bool, groups, target int, dp []bool) bool {
	if groups == 2 {
		clear(dp)
		dp[0] = true
		for i, w := range items {
			if used[i] {
				continue
			}
			for s := target; s >= w; s-- {
				if dp[s-w] {
					dp[s] = true
				}
			}
		}
		return dp[target]
	}

	var search func(start, sum int, chosen []int) bool
	search = func(start, sum int, chosen []int) bool {
		if sum == target {
			next := make([]bool, len(used))
			copy(next, used)
			for _, idx := range chosen {
				next[idx] = true
			}
			return CanDivide(items, next, groups-1, target, dp)
		}
		if sum > target {
			return false
		}
		for i := start; i < len(items); i++ {
			if used[i] {
				continue
			}
			if search(i+1, sum+items[i], append(chosen, i)) {
				return true
			}
		}
		return false
	}
	return search(0, 0, nil)
}

func Solve(items []int, groups int) int {
	total := 0
	for _, w := range items {
		total += w
	}
	if total%groups != 0 {
		return 0
	}
	target := total / groups

	used := make([]bool, len(items))
	dp := make([]bool, target+1)

	minLen, minQE := INF, INF

	for combo := range Combinations(len(items)) {
		if minLen != INF && minLen > len(combo) {
			break
		}

		sum, qe := 0, 1
		for _, idx := range combo {
			sum += items[idx]
			qe *= items[idx]
		}

		if sum != target || qe >= minQE || qe <= 0 {
			continue
		}

		for _, idx := range combo {
			used[idx] = true
		}

		ok := CanDivide(items, used, groups-1, target, dp)
		for _, idx := range combo {
			used[idx] = false
		}
		if !ok {
			continue
		}

		minLen = min(minLen, len(combo))
		minQE = min(minQE, qe)
	}

	return minQE
}

func main() {
	weights := ParseFile("./input.txt")
	fmt.Println(Solve(weights, 3))
	fmt.Println(Solve(weights, 4))
}
