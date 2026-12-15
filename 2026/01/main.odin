package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"

TEST :: #load("test.txt")
DATA :: #load("data.txt")

main :: proc() {
	defer free_all(context.temp_allocator)

	// Part 1
	fmt.print("Part 1: ")
	p1 := part1(DATA, context.temp_allocator)
	fmt.println(p1)

	// Part 2
	fmt.print("Part 2: ")
	p2 := part2(DATA, context.temp_allocator)
	fmt.println(p2)
}

read_input :: proc(input: []u8, allocator := context.allocator) -> [dynamic]string {
	lines := make([dynamic]string, allocator)
	data := string(input)

	for line in strings.split_lines_iterator(&data) {
		append(&lines, line)
	}

	return lines
}

Order :: enum {
	Highest,
	Lowest,
}

get_three :: proc(input: []u8, order: Order, allocator := context.allocator) -> int {
	lines := read_input(input, allocator)
	freq := make(map[string]int, len(lines))

	// count frequency
	for line in lines {
		freq[line] += 1
	}

	// sort by frequency
	entries, _ := slice.map_entries(freq, allocator)

	switch order {
	case .Highest:
		slice.reverse_sort_by(entries, proc(i, j: slice.Map_Entry(string, int)) -> bool {
			return i.value < j.value
		})
	case .Lowest:
		slice.sort_by(entries, proc(i, j: slice.Map_Entry(string, int)) -> bool {
			return i.value < j.value
		})
	}

	l1, _ := strconv.parse_int(entries[0].key)
	l2, _ := strconv.parse_int(entries[1].key)
	l3, _ := strconv.parse_int(entries[2].key)

	return l1 * l2 * l3
}

part1 :: proc(input: []u8, allocator := context.allocator) -> int {
	return get_three(input, .Highest, allocator)
}

part2 :: proc(input: []u8, allocator := context.allocator) -> int {
	return get_three(input, .Lowest, allocator)
}

@(test)
test_part1 :: proc(t: ^testing.T) {
	p1 := part1(TEST, context.temp_allocator)
	assert(p1 == 186276)
}


@(test)
test_part2 :: proc(t: ^testing.T) {
	p2 := part2(TEST, context.temp_allocator)
	assert(p2 == 193050)
}
