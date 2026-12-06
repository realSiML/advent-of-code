package main

import "core:testing"

@(test)
test_count_straight_squares :: proc(t: ^testing.T) {
	Test_Case :: struct {
		name: string,
		str:  string,
		want: int,
	}

	cases := []Test_Case {
		{
			"one square 1",
			"""
            #...#
            .....
            .....
            .....
            #...#
            """,
			1,
		},
		{
			"one square 2",
			"""
            .#..#
            .....
            .....
            .#..#
            .....
            """,
			1,
		},
		{
			"one square 3",
			"""
            .....
            .....
            .##..
            .##..
            .....
            """,
			1,
		},
		{
			"one square 4",
			"""
            #.###
            .##.#
            ##.##
            .#.#.
            .##.#
            """,
			1,
		},
		{
			"two squares 1",
			"""
            #..#
            .##.
            .##.
            #..#
            """,
			2,
		},
		{
			"two squares 2",
			"""
            #...#
            .....
            ..#.#
            .....
            #.#.#
            """,
			2,
		},
		{
			"two squares 3",
			"""
            #...#..
            .......
            ..#...#
            .......
            #...#..
            .......
            ..#...#
            """,
			2,
		},
		{
			"two squares 4",
			"""
            .##..
            .##.#
            .....
            #.##.
            ..##.
            """,
			2,
		},
		{
			"five squares 5",
			"""
            #.#.#
            .....
            #.#.#
            .....
            #.#.#
            """,
			5,
		},
		{
			"30 squares",
			"""
            #####
            #####
            #####
            #####
            #####
            """,
			30,
		},
	}

	for tc in cases {
		grid := parse_grid(tc.str)
		defer delete_grid(grid)

		got := count_straight_squares(grid)
		testing.expectf(
			t,
			got == tc.want,
			"[%s] expected %d, got %d",
			tc.name,
			tc.want,
			got,
		)
	}
}
@(test)
test_count_all_squares :: proc(t: ^testing.T) {
	Test_Case :: struct {
		name: string,
		str:  string,
		want: int,
	}

	cases := []Test_Case {
		{
			"one square 1",
			"""
            #...#
            .....
            .....
            .....
            #...#
            """,
			1,
		},
		{
			"one square 2",
			"""
            .#...
            ....#
            .....
            #....
            ...#.
            """,
			1,
		},
		{
			"one square 3",
			"""
            ..#..
            .....
            #...#
            .....
            ..#..
            """,
			1,
		},
		{
			"one square 4",
			"""
            ....#..
            .......
            #......
            .......
            ......#
            .......
            ..#....
            """,
			1,
		},
		{
			"six squares 1",
			"""
            #..#..#
            .......
            .......
            #..#..#
            .......
            .......
            #..#..#
            """,
			6,
		},
		{
			"six squares 2",
			"""
            ..#....
            ....#..
            .#....#
            ...#...
            #....#.
            ..#....
            ....#..
            """,
			6,
		},
		{
			"five squares",
			"""
            #.###
            .##.#
            ##.##
            .#.#.
            .##.#
            """,
			5,
		},
		{
			"196 squares",
			"""
            #######
            #######
            #######
            #######
            #######
            #######
            #######
            """,
			196,
		},
	}

	for tc in cases {
		grid := parse_grid(tc.str)
		defer delete_grid(grid)

		got := count_all_squares(grid)
		testing.expectf(
			t,
			got == tc.want,
			"[%s] expected %d, got %d",
			tc.name,
			tc.want,
			got,
		)
	}
}
