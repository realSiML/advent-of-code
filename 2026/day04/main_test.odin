package main

import "core:testing"

@(test)
test_count_min_instructions :: proc(t: ^testing.T) {
	Test_Case :: struct {
		name: string,
		str:  string,
		want: int,
	}

	cases := []Test_Case {
		{"first", "rgbrgbrgbr", 3},
		{"second", "?rv", 2},
		{"third", "o??v???y", 5},
		{"fourth", "??bg?v??", 4},
		{"fifth", "??b?????", 1},
		{"sixth", "???", 1},
		{"seventh", "r?v", 3},
	}

	for tc in cases {
		colors := parse_colors(tc.str)
		defer delete(colors)

		got := count_min_instructions(colors)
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
