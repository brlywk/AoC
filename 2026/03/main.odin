package main

import "core:fmt"
import "core:log"
import "core:strings"
import "core:testing"

DATA :: #load("data.txt")

Coord :: [2]int

parse_input :: proc(input: []u8) -> []string {
	lines := strings.split_lines(strings.trim_space(string(input)), context.temp_allocator)

	return lines
}

////////////////////////////////////////////////////////////////////////////////
// Main
////////////////////////////////////////////////////////////////////////////////

main :: proc() {
	defer free_all(context.temp_allocator)

	p1 := part1(DATA)
	fmt.println("Part 1:", p1)
}

////////////////////////////////////////////////////////////////////////////////
// Part 1
////////////////////////////////////////////////////////////////////////////////

part1 :: proc(input: []u8) -> int {
	count := 0
	rows := parse_input(input)

	for row, top in rows {
		for c, left in row {
			if c != '#' do continue

			// A tree can belong to more than one square, so we need to check
			// every possible position.
			for right in left + 1 ..< len(row) {
				side := right - left
				if top + side >= len(rows) do break
				if row[right] != '#' do continue

				bottom := rows[top + side]
				if bottom[left] == '#' && bottom[right] == '#' {
					count += 1
				}
			}
		}
	}

	return count
}


////////////////////////////////////////////////////////////////////////////////
// Tests
////////////////////////////////////////////////////////////////////////////////

@(test)
part1_test :: proc(t: ^testing.T) {
	testing.cleanup(t, proc(_: rawptr) {free_all(context.temp_allocator)}, nil)

	tests := []struct {
		input:   string,
		squares: int,
	} {


		// 1 Square
		{`#...#
.....
.....
.....
#...#`, 1},
		{`.#..#
.....
.....
.#..#
.....
`, 1},
		{`.....
.....
.##..
.##..
.....`, 1},
		{`#.###
.##.#
##.##
.#.#.
.##.#`, 1},
		// 2 Squares
		{`#..#
.##.
.##.
#..#`, 2},
		{`#...#
.....
..#.#
.....
#.#.#
`, 2},
		{`#...#..
.......
..#...#
.......
#...#..
.......
..#...#`, 2},
		{`.##..
.##.#
.....
#.##.
..##.`, 2},
		// 5 Squares
		{`#.#.#
.....
#.#.#
.....
#.#.#`, 5},
		// 30 Squares
		{`#####
#####
#####
#####
#####

            `, 30},
	}

	for tt in tests {
		f := transmute([]u8)string(tt.input)
		p1 := part1(f)
		testing.expect_value(t, p1, tt.squares)
	}
}
