package main

import "core:testing"

@(test)
test_press_button :: proc(t: ^testing.T) {
	Test_Case :: struct {
		name:   string,
		button: Button,
		value:  int,
		want:   int,
	}

	cases := []Test_Case {
		{"Append 3 to 0", Button{.Append, 3, 0}, 0, 3},
		{"Append 3 to 3", Button{.Append, 3, 0}, 3, 33},
		{"Multiply 11 by 0", Button{.Multiply, 11, 0}, 0, 0},
		{"Multiply 11 by 123", Button{.Multiply, 11, 0}, 123, 1353},
		{"Divide 118 by 7", Button{.Divide, 7, 0}, 118, 16},
		{"Divide 16 by 7", Button{.Divide, 7, 0}, 16, 2},
		{"Replace 101 from 1 to 8", Button{.Replace, 1, 8}, 101, 808},
		{"Replace 0 from 0 to 8", Button{.Replace, 0, 8}, 0, 8},
		{"Octal 123", Button{.Octal, 0, 0}, 123, 173},
		{"Octal 173", Button{.Octal, 0, 0}, 173, 255},
		{"Remove 26", Button{.Remove, 0, 0}, 26, 2},
		{"Remove 2", Button{.Remove, 0, 0}, 2, 0},
	}

	for tc in cases {
		got := press_button(tc.button, tc.value)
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
