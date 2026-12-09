package main

import "core:container/queue"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

Graph :: map[int][dynamic]int

destroy_graph :: proc(graph: ^Graph) {
	for _, v in graph {
		delete(v)
	}
	delete(graph^)
}

parse_file :: proc(path: string) -> Graph {
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read input file")
		os.exit(1)
	}
	defer delete(data)

	return parse_grid(string(data))
}

parse_grid :: proc(content: string) -> Graph {
	trimmed := strings.trim_space(content)
	lines := strings.split_lines(trimmed)
	defer delete(lines)

	graph: Graph

	for line in lines {
		vertex_id_str, _, rest := strings.partition(line, "-")

		vertex_id, ok := strconv.parse_int(vertex_id_str)
		if !ok {
			fmt.eprintf("Failed to parse vertex id = %s\n", vertex_id_str)
			os.exit(1)
		}

		for id_str in strings.split_by_byte_iterator(&rest, ',') {
			id, ok := strconv.parse_int(id_str)
			if !ok {
				fmt.eprintf("Failed to parse vertex id = %s\n", id_str)
				os.exit(1)
			}

			if _, ok := graph[vertex_id]; !ok {
				graph[vertex_id] = make([dynamic]int, 0, 4)
			}
			append(&graph[vertex_id], id)

			if _, ok := graph[id]; !ok {
				graph[id] = make([dynamic]int, 0, 4)
			}
			append(&graph[id], vertex_id)
		}
	}

	return graph
}

part_one :: proc() {
	graph := parse_file("./input.txt")
	defer destroy_graph(&graph)

	q: queue.Queue(int)
	queue.init(&q)
	defer queue.destroy(&q)

	for len(graph) > 1 {
		for k, v in graph {
			if len(v) < 4 {
				queue.push_back(&q, k)
			}
		}

		for queue.len(q) > 0 {
			v := queue.pop_front(&q)
			neighbors := graph[v]

			for neighbor in neighbors {
				idx, _ := slice.linear_search(graph[neighbor][:], v)
				unordered_remove(&graph[neighbor], idx)
			}
			delete(neighbors)
			delete_key(&graph, v)
		}
	}

	for k in graph do fmt.println(k)
}

main :: proc() {
	part_one()
}
