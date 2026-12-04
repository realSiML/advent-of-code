package main

import pq "core:container/priority_queue"
import "core:debug/trace"
import "core:fmt"
import "core:math"
import "core:os"
import "core:strconv"
import "core:strings"

FreqItem :: struct {
	id:    int,
	count: int,
}

solve :: proc(cmp: proc(a, b: FreqItem) -> bool, n: int = 3) -> int {
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read file: %v", err)
		os.exit(1)
	}
	defer delete(data)

	freq: map[int]int
	defer delete(freq)

	lines := strings.split_lines(string(data))
	defer delete(lines)
	for line in lines {
		if id, ok := strconv.parse_int(line); ok {
			freq[id] += 1
		}
	}

	q: pq.Priority_Queue(FreqItem)
	pq.init(&q, cmp, pq.default_swap_proc(FreqItem))
	defer pq.destroy(&q)

	for id, count in freq {
		pq.push(&q, FreqItem{id, count})
		if pq.len(q) > n {
			pq.pop(&q)
		}
	}

	top_n := make([]int, 3)
	defer delete(top_n)
	for i in 0 ..< n {
		top_n[i] = pq.pop(&q).id
	}

	return math.prod(top_n[:])
}

part_one :: proc() {
	ans := solve(proc(a, b: FreqItem) -> bool {return a.count < b.count})
	fmt.println(ans)
}

part_two :: proc() {
	ans := solve(proc(a, b: FreqItem) -> bool {return a.count > b.count})
	fmt.println(ans)
}


main :: proc() {
	when ODIN_DEBUG {
		track: trace.Tracking_Allocator
		trace.tracking_allocator_init(&track, context.allocator)
		context.allocator = trace.tracking_allocator(&track)
		defer {
			trace.tracking_allocator_print_results(&track)
			trace.tracking_allocator_destroy(&track)
		}
	}

	part_one()
	part_two()
}
