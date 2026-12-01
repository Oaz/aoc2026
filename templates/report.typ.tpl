#import "../shared.typ": *
#import "core.typ": part1, part2

#let input = read("input.txt")

#show: aoc-report.with(day: "{{DAY}}", title: "one-line summary of the puzzle")

= Part 1

Short description of the approach.

#let ex1 = "data of the first example"

== Example 1
#example-data(ex1)
#answer(part1(ex1), expected: none)

== Input
#answer(part1(input))

= Part 2

Short description of the approach.

#let ex1b = "data of the part 2 example"

== Example 1
#example-data(ex1b)
#answer(part2(ex1b), expected: none)

== Input
#answer(part2(input))
