package main

import "core:fmt"
import "core:mem"
import "core:os"
import "core:strings"

Color :: enum {
	None = 0,
	Red,
	Orange,
	Yellow,
	Green,
	Blue,
	Violet,
}

parse_file :: proc(path: string) -> []string {
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil {
		fmt.eprintf("Failed to read input file: %s\n", err)
		os.exit(1)
	}
	defer delete(data)

	lines: [dynamic]string
	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		if len(line) > 0 {
			append(&lines, strings.clone(line))
		}
	}

	return lines[:]
}

parse_colors :: proc(line: string) -> []Color {
	colors := make([]Color, len(line))
	for r, i in line {
		c: Color
		switch r {
		case 'r':
			c = .Red
		case 'o':
			c = .Orange
		case 'y':
			c = .Yellow
		case 'g':
			c = .Green
		case 'b':
			c = .Blue
		case 'v':
			c = .Violet
		case '?':
			c = .None
		case:
			fmt.eprintf("Unexpected character: %v(%d)\n", r, r)
			os.exit(1)
		}
		colors[i] = c
	}

	return colors
}

count_min_instructions :: proc(colors: []Color) -> int {
	color_set := make(map[Color]struct{})
	defer delete(color_set)
	for color in colors {
		if color != .None do color_set[color] = {}
	}

	if len(color_set) <= 1 do return 1

	first := make([]Color, len(colors))
	defer delete(first)

	for size in len(color_set) ..< len(colors) {
		mem.zero_slice(first[:size])
		ok := true
		for i in 0 ..< len(colors) {
			r := i % size
			c := colors[i]
			if c == .None do continue
			if first[r] == .None {
				first[r] = c
			} else if first[r] != c {
				ok = false
				break
			}
		}
		if ok do return size
	}

	return len(colors)
}

part_one :: proc() {
	lines := parse_file("./input1.txt")
	defer {
		for line in lines do delete(line)
		delete(lines)
	}

	count := 0
	for line in lines {
		colors := parse_colors(line)
		defer delete(colors)
		count += count_min_instructions(colors)
	}

	fmt.println(count)
}

part_two :: proc() {
	lines := parse_file("./input2.txt")
	defer {
		for line in lines do delete(line)
		delete(lines)
	}

	count := 0
	for line in lines {
		colors := parse_colors(line)
		defer delete(colors)
		count += count_min_instructions(colors)
	}

	fmt.println(count)
}

main :: proc() {
	part_one()
	part_two()
}
