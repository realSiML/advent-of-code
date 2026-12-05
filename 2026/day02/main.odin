package main

import "core:fmt"
import "core:os"
import "core:strings"

Color :: enum {
	Red,
	Orange,
	Yellow,
	Green,
	Blue,
	Violet,
}

parse_instructions :: proc(path: string) -> []Color {
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil {
		fmt.eprintf("Failed to read file: %s", err)
		os.exit(1)
	}
	defer delete(data)

	line := strings.trim_right_space(string(data))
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
		case:
			fmt.eprintf("Unexpected character: %s\n", r)
			os.exit(1)
		}
		colors[i] = c
	}

	return colors
}

calculate_distance :: proc(curr, next: Color) -> int {
	dist: int = ---
	if next == curr {
		dist = len(Color)
	} else {
		dist = int(next - curr) %% len(Color)
	}
	return dist
}

part_one :: proc() {
	instructions := parse_instructions("./input.txt")
	defer delete(instructions)

	total_dist := 0
	for next_color in instructions {
		curr_color := cast(Color)(total_dist % len(Color))
		total_dist += calculate_distance(curr_color, next_color)
	}

	fmt.println(total_dist)
}

part_two :: proc() {
	instructions := parse_instructions("./input.txt")
	defer delete(instructions)

	color_freq := make(map[Color]int, len(Color))
	defer delete(color_freq)
	for c in instructions {
		color_freq[c] += 1
	}

	total_dist := 0
	curr_color, next_color: Color = .Red, .Red
	for len(color_freq) > 0 {
		dist := calculate_distance(curr_color, next_color)
		if count, ok := color_freq[next_color]; ok {
			total_dist += dist + (count - 1) * len(Color)
			delete_key(&color_freq, next_color)
			curr_color = next_color
		}
		next_color_int := (int(next_color) - 1) %% len(Color)
		next_color = Color(next_color_int)
	}

	fmt.println(total_dist)
}

main :: proc() {
	part_one()
	part_two()
}
