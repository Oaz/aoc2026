#import "core.typ": *

#let input = read("input.txt")

#show: aoc-report.with(day: "{{DAY}}", title: "one-line-summary-of-the-puzzle")

= Part 1

== Example 1
#let ex1 = "data of the first example"
#example-data(ex1)
#answer(part1(ex1), expected: none)

== Input
#answer(part1(input))

= Part 2

== Example 2
#let ex2 = "data of the part 2 example"
#example-data(ex2)
#answer(part2(ex2), expected: none)

== Input
#answer(part2(input))
