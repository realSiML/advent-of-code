package main

import "core:fmt"
import "core:os"
import "core:strings"

parse_grid :: proc(content: string) -> Grid2D(bool) {
	trimmed := strings.trim_space(content)
	lines := strings.split_lines(trimmed)
	defer delete(lines)

	width, height := len(lines[0]), len(lines)
	grid := make_grid(bool, width, height)

	i: int
	for row in lines {
		for r in row {
			grid.data[i] = (r == '#')
			i += 1
		}
	}

	return grid
}

parse_file :: proc(path: string) -> Grid2D(bool) {
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read input file")
		os.exit(1)
	}
	defer delete(data)

	return parse_grid(string(data))
}

count_straight_squares :: proc(g: Grid2D(bool)) -> int {
	count := 0
	//   increase square size
	for size := 1; size < g.width; size += 1 {
		//  move square vertically
		for y := 0; y + size < g.height; y += 1 {
			// move square horizontally
			for x := 0; x + size < g.width; x += 1 {
				if grid_get(g, y, x) &&
				   grid_get(g, y, x + size) &&
				   grid_get(g, y + size, x) &&
				   grid_get(g, y + size, x + size) {
					count += 1
				}
			}
		}
	}
	return count
}

count_all_squares :: proc(g: Grid2D(bool)) -> int {
	count := 0
	for ay in 0 ..< g.height {
		for ax in 0 ..< g.width {
			if !grid_get(g, ay, ax) do continue
			for by in 0 ..< g.height {
				for bx in 0 ..< g.width {
					if !grid_get(g, by, bx) do continue
					if ax == bx && ay == by do continue
					// A < B
					if ay > by || (ay == by && ax > bx) do continue

					vecx, vecy := bx - ax, by - ay
					cx, cy := bx - vecy, by + vecx
					dx, dy := ax - vecy, ay + vecx

					if cx < 0 || cx >= g.width || cy < 0 || cy >= g.height do continue
					if dx < 0 || dx >= g.width || dy < 0 || dy >= g.height do continue
					if !grid_get(g, cy, cx) || !grid_get(g, dy, dx) do continue
					// A < D
					if ay > dy || (ay == dy && ax > dx) do continue

					count += 1
				}
			}
		}
	}
	return count
}

part_one :: proc() {
	grid := parse_file("./input.txt")
	defer delete_grid(grid)
	fmt.println(count_straight_squares(grid))
}

part_two :: proc() {
	grid := parse_file("./input.txt")
	defer delete_grid(grid)
	fmt.println(count_all_squares(grid))
}

main :: proc() {
	part_one()
	part_two()
}
