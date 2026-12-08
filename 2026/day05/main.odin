package main

import "base:runtime"
import "core:container/queue"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

Button_Type :: enum {
	Append,
	Multiply,
	Divide,
	Replace,
	Octal,
	Remove,
}

Button :: struct {
	type:         Button_Type,
	value, extra: int,
}

parse_file :: proc(path: string) -> []Button {
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil {
		fmt.eprintf("Failed to read input file: %s\n", err)
		os.exit(1)
	}
	defer delete(data)

	buttons: [dynamic]Button
	it := strings.trim_space(string(data))
	for button in strings.split_iterator(&it, " ") {
		if len(button) > 0 {
			append(&buttons, parse_button(button))
		}
	}

	return buttons[:]
}

parse_button :: proc(text: string) -> Button {
	if text[0] == '[' && text[len(text) - 1] != ']' {
		fmt.eprintf("Error parsing button: '%s'\n", text)
		os.exit(1)
	}

	type: Button_Type
	value, extra: int
	inner_text := text[1:len(text) - 1]
	first, rest := inner_text[0], inner_text[1:]

	ok: bool = true
	if '0' <= first && first <= '9' {
		if strings.contains(inner_text, "->") {
			type = .Replace
			parts := strings.split_n(inner_text, "->", 2)
			defer delete(parts)
			value = parse_int_or_exit(parts[0])
			extra = parse_int_or_exit(parts[1])
		} else {
			type = .Append
			value = parse_int_or_exit(inner_text)
		}
	} else if first == '*' {
		type = .Multiply
		value = parse_int_or_exit(rest)
	} else if first == '/' {
		type = .Divide
		value = parse_int_or_exit(rest)
	} else if inner_text == "oct" {
		type = .Octal
	} else if inner_text == "bksp" {
		type = .Remove
	} else {
		fmt.eprintf("Error parsing button: '%s'\n", text)
		os.exit(1)
	}

	return Button{type, value, extra}
}

parse_int_or_exit :: proc(s: string) -> int {
	value, ok := strconv.parse_int(s)
	if !ok || value < 0 {
		fmt.eprintf("Error parsing int: '%s'\n", s)
		os.exit(1)
	}
	return value
}

press_button :: proc(button: Button, old: int) -> (new: int) {
	switch button.type {
	case .Append:
		if old == 0 do new = button.value
		else do new = old * 10 + button.value
	case .Multiply:
		new = old * button.value
	case .Divide:
		if button.value != 0 do new = old / button.value
	case .Replace:
		runtime.DEFAULT_TEMP_ALLOCATOR_TEMP_GUARD()
		buf1, buf2, buf3: [20]byte
		value_str, _ := strconv.write_int(buf1[:], i64(old), 10)
		bvalue_str, _ := strconv.write_int(buf2[:], i64(button.value), 10)
		extra_str, _ := strconv.write_int(buf3[:], i64(button.extra), 10)
		replaced, _ := strings.replace_all(
			value_str,
			bvalue_str,
			extra_str,
			context.temp_allocator,
		)
		new, _ = strconv.parse_int(replaced)
	case .Octal:
		new = dec_to_octal_as_int(old)
	case .Remove:
		new = old / 10
	}

	return new
}

dec_to_octal_as_int :: proc(n: int) -> int {
	n := n
	result: int = 0
	multiplier: int = 1
	for n > 0 {
		digit := n % 8
		result += digit * multiplier
		multiplier *= 10
		n /= 8
	}
	return result
}

part_one :: proc() {
	buttons := parse_file("./input.txt")
	defer delete(buttons)

	seen: [1000]bool

	for b1 in buttons {
		v1 := press_button(b1, 0)
		seen[v1] = true
		for b2 in buttons {
			v2 := press_button(b2, v1)
			seen[v2] = true
			for b3 in buttons {
				v3 := press_button(b3, v2)
				seen[v3] = true
			}
		}
	}

	sum := 0
	for ok, i in seen {
		if ok do sum += i
	}

	fmt.println(sum)
}

part_two :: proc() {
	buttons := parse_file("./input.txt")
	defer delete(buttons)

	MAX_NUM :: 9999
	seen: [MAX_NUM + 1]bool
	q: queue.Queue(int)
	queue.init(&q)
	defer queue.destroy(&q)

	seen[0] = true
	queue.push_back(&q, 0)
	for queue.len(q) > 0 {
		curr := queue.pop_front(&q)
		for button in buttons {
			next := press_button(button, curr)
			if next > MAX_NUM || seen[next] do continue
			seen[next] = true
			queue.push_back(&q, next)
		}
	}

	sum := 0
	for ok, i in seen {
		if ok do sum += i
	}

	fmt.println(sum)
}

main :: proc() {
	part_one()
	part_two()
}
