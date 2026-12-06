#import "../shared.typ": *
#import "core.typ": *

#let input = read("input.txt")

#show: aoc-report.with(day: "06", title: "Obscured Airfield")

= Part 1

== parse connections

#let ex0 = "
7-8
1569-2364
1-4,6
1579-2364,354
5-7,6,2
1589-2364,354,4891
"
#example-data(ex0)
#answer(parse-connections(ex0), expected: (
  "7": make-set("8"),
  "1569": make-set("2364"),
  "1": make-set("4", "6"),
  "1579": make-set("2364", "354"),
  "5": make-set("7", "6", "2"),
  "1589": make-set("2364", "354", "4891"),
))

== Example 1

#let ex1 = "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"

#example-data(ex1)

Read connections
#answer(read-connections(ex1), expected: (
  "7": make-set("8", "5"),
  "6": make-set("9", "8", "1", "5"),
  "1": make-set("4", "6", "3"),
  "5": make-set("7", "6", "2"),
  "9": make-set("2", "4", "6"),
  "3": make-set("1", "8"),
  "8": make-set("3", "7", "6"),
  "4": make-set("1", "9"),
  "2": make-set("5", "9"),
))

#answer(center(ex1), expected: "6")

== Input
#let center = center(input)
#answer(center, expected: "1655")

#pagebreak()

= Part 2

== Analyzing the specs
Considering the given coordinates, the items 1, 2, and 3 are arranged as following:
#grid(
  columns: 4,
  gutter: 1em,
  fill: (x, y) => if x == 0 or y == 0 { luma(200) } else { none },
  [], [29], [47], [56],
  [30], [], [1], [],
  [35], [], [], [3],
  [59], [2], [], [],
)

== Analyzing the input
Moreover, we see that, at least in our input, items 1 and 3 and at the same distance from the edge of the grid.
- Layer 0 is the outermost set of lights, those which have less than 4 connections.
- Layer 1 is composed of the lights that are connected to layer 0 but not part of it.
- And so on...

#let lights = lights(input)

#grid(
  columns: 2,
  gutter: 1em,
  [Id], [Layer],
  [1], [#lights.layers.at("1")],
  [2], [#lights.layers.at("2")],
  [3], [#lights.layers.at("3")],
  [2026], [#lights.layers.at("2026")],
  [#center], [#lights.layers.at(center)],
)

#let inner-layer = lights.layers.at("1")

So we can fill the IDs in top row and last column of the inner grid at layer #inner-layer.
#let initial-grid = initial-grid(lights)
#draw-lights-grid(initial-grid)

#pagebreak()

== Iterating

Since we know that ID 2026 is inside this inner grid, we can fill the remaining IDs starting from the top right and moving towards the bottom left. We will stop when the ID 2026 is found.

\

#let (filled-grid, (dx,dy)) = fill-grid(lights, initial-grid, stop-at-2026)
#draw-lights-grid(filled-grid)

#answer((p3.x - initial-grid.len() + 1 + dx, p1.y + dy), expected: (42,57))

