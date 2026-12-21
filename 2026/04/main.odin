package main

import "core:fmt"
import "core:strings"
import "core:testing"

TEST :: #load("test.txt")
DATA :: #load("data.txt")

parse_input :: proc(input: string) -> []string {
	lines := strings.split_lines(input, context.temp_allocator)

	for &line in lines {
		line = strings.trim_space(line)
	}

	return lines
}

////////////////////////////////////////////////////////////////////////////////
// Main
////////////////////////////////////////////////////////////////////////////////

main :: proc() {
	defer free_all(context.temp_allocator)

	p1 := part1(string(DATA))
	fmt.println("Part 1:", p1)
}

////////////////////////////////////////////////////////////////////////////////
// Part 1
////////////////////////////////////////////////////////////////////////////////

part1 :: proc(input: string) -> int {
	barcodes := parse_input(input)

	return 42
}

////////////////////////////////////////////////////////////////////////////////
// Tests
////////////////////////////////////////////////////////////////////////////////

@(test)
part1_test :: proc(t: ^testing.T) {
	testing.cleanup(t, proc(_: rawptr) {free_all(context.temp_allocator)}, nil)

	p1 := part1(string(TEST))
	testing.expect_value(t, p1, 16)
}
