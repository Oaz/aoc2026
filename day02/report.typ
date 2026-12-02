#import "../shared.typ": *
#import "core.typ": next-total-distance, total-distance, best-program, max-distance

#let input = read("input.txt").trim()

#show: aoc-report.with(day: "02", title: "Fulminating Farmland")

= Part 1

== Steps
#answer(next-total-distance(0,"o"), expected: 1)
#answer(next-total-distance(1,"b"), expected: 4)
#answer(next-total-distance(4,"b"), expected: 10)
#answer(next-total-distance(10,"v"), expected: 11)
#answer(next-total-distance(11,"b"), expected: 16)

#let example-part1(program,expected) = {
  example-data(program)
  answer(total-distance(program), expected: expected)
}

== Example 1
#example-part1("obbvb", 16)

== Example 2
#example-part1("roygbv", 11)

== Example 3
#example-part1("vbgyor", 30)

== Example 4
#example-part1("vvvvvv", 35)

== Input
#answer(total-distance(input), expected: 3926)

= Part 2

#let example-part2(program,expected) = {
  example-data(program)
  answer(max-distance(program), expected: expected)
}

== Example 1
#example-part2("rybryb", 32)
#answer(best-program("rybryb"), expected: "rrbbyy")

== Example 2
#example-part2("vrvbvg", 33)
#answer(best-program("vrvbvg"), expected: "rvvvbg")

== Example 3
#example-part2("groovyyoyo", 55)

== Example 4
#example-part2("roygbvroygbvroygbv", 103)

== Input
#answer(max-distance(input), expected: 6259)
