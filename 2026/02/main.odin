package main

import "core:bytes"
import "core:fmt"
import "core:testing"

// Input data is the actual programming of the robot, i.e. the sequence of
// waypoints to go to.
DATA :: #load("data.txt")

// Waypoints always have the same repeating pattern of:
// Red
// Orange
// Yellow
// Green
// Blue
// Violet
WAYPOINT_PATTERN :: "roygbv"
//                   ^ Red is also always the starting point


// Note to self: All of the functions in here are not very robust and rely fully
// on AoC having well-formed input (so no boundary tests or found tests,
// although they would normally be necessary) ;)

main :: proc() {
	wp1 := WAYPOINTS
	p1 := part1(DATA, wp1)
	fmt.println("Part 1:", p1)

	wp2 := WAYPOINTS
	p2 := part2(DATA, wp2)
	fmt.println("Part 2:", p2)

	free_all(context.temp_allocator)
}

////////////////////////////////////////////////////////////////////////////////
// Structs & Co.
////////////////////////////////////////////////////////////////////////////////

Waypoint :: struct($N: int) {
	points: [N]u8,
	cursor: int,
}

wp_next :: proc(wp: ^Waypoint(6)) -> u8 {
	l := len(wp.points) - 1
	wp.cursor = wp.cursor + 1 > l ? 0 : wp.cursor + 1

	return wp.points[wp.cursor]
}

// Go to the next occurance of `next` and return the steps taken.
wp_go_to :: proc(wp: ^Waypoint(6), next: u8) -> int {
	// we always need to move at least one
	w := wp_next(wp)
	n := 1

	for w != next {
		w = wp_next(wp)
		n += 1
	}

	return n
}

wp_dist_from_current :: proc(wp: Waypoint(6)) -> []u8 {
	dists := make([]u8, len(wp.points), context.temp_allocator)

	// max. distance from current is basically always the points in reverse
	// order from the current cursor -> roygbv max distances is rvbgyo
	n := len(wp.points)

	for w, i in wp.points {
		dists[(wp.cursor - i + n) % n] = w
	}


	return dists
}

WAYPOINTS :: Waypoint(6) {
	points = {'r', 'o', 'y', 'g', 'b', 'v'},
	cursor = 0,
}

////////////////////////////////////////////////////////////////////////////////
// Part 1
////////////////////////////////////////////////////////////////////////////////

part1 :: proc(orders: []u8, wp: Waypoint(6)) -> int {
	wp := wp
	sum := 0

	for o in bytes.trim_right_space(orders) {
		sum += wp_go_to(&wp, o)
	}

	return sum
}

////////////////////////////////////////////////////////////////////////////////
// Part 2
////////////////////////////////////////////////////////////////////////////////

part2 :: proc(orders: []u8, wp: Waypoint(6)) -> int {
	wp := wp
	orders := bytes.trim_right_space(orders)
	sum := 0
	orders_by_count := order_wp_counts(orders)

	dists := wp_dist_from_current(wp)

	for o in dists {
		count := orders_by_count[o]
		if count == 0 do continue

		// We always travel one first.
		sum += wp_go_to(&wp, o)

		// Every subsequent occurrence is a full lap.
		sum += (count - 1) * len(wp.points)
	}

	return sum
}

order_wp_counts :: proc(orders: []u8) -> map[u8]int {
	m := make(map[u8]int, context.temp_allocator)

	for o in orders {
		m[o] += 1
	}

	return m
}

////////////////////////////////////////////////////////////////////////////////
// Tests
////////////////////////////////////////////////////////////////////////////////

@(test)
part1_test :: proc(t: ^testing.T) {
	tests := []struct {
		orders: string,
		steps:  int,
	}{{"obbvb", 16}, {"roygbv", 11}, {"vbgyor", 30}, {"vvvvvv", 35}}

	for tt in tests {
		o := transmute([]u8)tt.orders
		wp := WAYPOINTS

		p1 := part1(o, wp)
		testing.expect_value(t, p1, tt.steps)
	}
}

@(test)
part2_test :: proc(t: ^testing.T) {
	testing.cleanup(t, proc(_: rawptr) {free_all(context.temp_allocator)}, nil)

	tests := []struct {
		orders: string,
		steps:  int,
	} {
		{"rybryb", 32}, // should be rearranged to rrbbyy
		{"vrvbvg", 33}, // rvvvbg
		{"groovyyoyo", 55},
		{"roygbvroygbvroygbv", 103},
	}

	for tt in tests {
		o := transmute([]u8)tt.orders
		wp := WAYPOINTS

		p2 := part2(o, wp)
		testing.expect_value(t, p2, tt.steps)
	}
}

@(test)
wp_next_test :: proc(t: ^testing.T) {
	wp := WAYPOINTS

	// wp is `roygbv`
	n1 := wp_next(&wp)
	testing.expect_value(t, n1, 'o')

	wp.cursor = 5
	n2 := wp_next(&wp)
	testing.expect_value(t, n2, 'r')
}

@(test)
wp_dist_test :: proc(t: ^testing.T) {
	wp := WAYPOINTS

	// wp = roygbv
	// for cursor c = 0 -> rvbgyo
	d1 := wp_dist_from_current(wp)
	testing.expect_value(t, string(d1), "rvbgyo")
	// c = 1 -> orvbgy
	wp.cursor = 1
	d2 := wp_dist_from_current(wp)
	testing.expect_value(t, string(d2), "orvbgy")
}
