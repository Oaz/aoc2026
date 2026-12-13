#import "../shared.typ": *
#import "core.typ": *

#let input = read("input.txt")

#show: aoc-report.with(day: "10", title: "Icy Expanse")

= Part 1

== Example 1

#let ex1 = "###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
"

#example-data(ex1)

#let lake1 = read-lake(ex1)

=== Region 1
#let region1 = lake1.first()

==== Leftmost robot
#answer(distance-to-shelter(region1.at(0)), expected: 8)
==== Middle robot
#answer(distance-to-shelter(region1.at(1)), expected: 8)
==== Last robot
#answer(distance-to-shelter(region1.at(2)), expected: 12)
==== Region
#answer(distance-to-region(region1), expected: 28)

=== Region 2
#answer(distance-to-region(lake1.at(1)), expected: 36)

=== Region 3
#answer(distance-to-region(lake1.at(2)), expected: 48)

=== Full Lake
#answer(part1(ex1), expected: 48384)

== Input

#answer(part1(input), expected: 32170844160)

= Part 2

== Example 1

=== Region 1

#answer(broadcast-distance-to-region(region1), expected: 21)

=== Region 2
#answer(broadcast-distance-to-region(lake1.at(1)), expected: 16)

=== Region 3
#answer(broadcast-distance-to-region(lake1.at(2)), expected: 34)

=== Full Lake
#answer(part2(ex1), expected: 11424)


== Input

#answer(part2(input), expected: 730422000)
