#import "../shared.typ": *
#import "core.typ": part1, part2

#let input = read("input.txt")

#show: aoc-report.with(day: "01", title: "Dusty Shed")

= Part 1

#let ex1 = "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"

== Example 1
#example-data(ex1)
#answer(part1(ex1), expected: 186276)

== Input
#answer(part1(input), expected: 369234600)

= Part 2

== Example 1
#answer(part2(ex1), expected: 193050)

== Input
#answer(part2(input), expected: 449414595)
