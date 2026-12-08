#import "../shared.typ": *
#import "core.typ": *

#let input = read("input.txt")

#show: aoc-report.with(day: "08", title: "Word Pass")

= Part 1

#let ex1 = "Seed: abcde
Password start: 60
Password length: 8"

== Get parameters

#answer(read-parameters(ex1), expected: (seed: "abcde", start: 60, length: 8))

== Example 1
#example-data(ex1)
#answer(step("abcde",1), expected: "abcdea")
#answer(step("abcdea",2), expected: "abcdeacb")
#answer(step("abcdeacb",3), expected: "abcdeacbedc")
#answer(step("abcdeacbedc",4), expected: "abcdeacbedccaed")
#answer(step("abcdeacbedccaed",5), expected: "abcdeacbedccaedebcae")
#answer(step("abcdeacbedccaedebcae",6), expected: "abcdeacbedccaedebcaecdebca")

=== Password
#answer(part1(ex1), expected: "dceacbed")

== Input
#answer(part1(input), expected: "sgpnwrsgjdgpdrsg")

#pagebreak()

= Part 2

== Another perspective

We write the generated chars on a grid, right aligned, one row per generation step. \
We see that the last columns is identical to the full generated sequence, including the seed. \
We also see that, each column is a shifted upward and truncated version of the column immediately to its right.

#let cellify(xs, size) = {
  let cs = ()
  let s = 0
  for n in range(1, size + 1) {
    cs = cs + ("_",)*(size - n) + xs.slice(s, count:n)
    s += n
  }
  return cs
}

#let gridify(xs, size, fill: none) = {
  grid(
    columns: size,
    gutter: 3pt,
    fill: fill,
    ..cellify(xs, size).map(c => [#c])
  )
}

#let cells(input, max) = {
  let p = read-parameters(input)
  return grow(p, max*max).clusters().slice(p.seed.len())
}

#text(size: 12pt)[
#gridify(
  {
    let p = read-parameters(ex1)
    grow(p, 200).clusters().slice(p.seed.len())
  },
  20,
  fill:(x, y) => if calc.odd(x+y) { luma(220) } else { none }
)
]

== Lines and Ranks

For each cell, we compute its line and its diagonal rank.

#text(size: 7pt)[
#gridify(
  range(0, 400).map(d => find-rank(d).at(0)),
  20
)
]

#text(size: 7pt)[
#gridify(
  range(0, 400).map(d => find-rank(d).at(1)),
  20
)
]

== Reference index

From there, we can compute the reference index of each cell, that is the index of the char in the initial seed.

#text(size: 10pt)[
#gridify(
  range(5, 400).map(k => ref-index(5, k)),
  20
)
]

#answer(ref-index(5, 5), expected: 0)
#answer(ref-index(5, 6), expected: 2)
#answer(ref-index(5, 7), expected: 1)
#answer(ref-index(5, 8), expected: 4)
#answer(ref-index(5, 9), expected: 3)
#answer(ref-index(5, 10), expected: 2)

== Example 1
#answer(part2(ex1), expected: "edebcaac")

== Input
#answer(part2(input), expected: "wrrdpgjdnwgsgjdn")

