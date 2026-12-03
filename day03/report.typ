#import "../shared.typ": *
#import "core.typ": *

#let input = read("input.txt")

#show: aoc-report.with(day: "03", title: "Foggy Forest")

= Parsing the input
  
#let ex21 = "#..#\n.##.\n.##.\n#..#\n"
#example-data(ex21)
#answer(trees(ex21), expected: (
  (true, false, false, true),
  (false, true, true, false),
  (false, true, true, false),
  (true, false, false, true),
))

= Part 1

#let check-is-grid-aligned-square(ex, r1, c1, c2, expected) = {
  [Square check: row #r1, columns #c1, #c2 \ ]
  if expected {
    let ((r3, c3), (r4, c4)) = bottoms(r1, c1, r1, c2)
    example-data(ex, highlights: ((r1, c1), (r1, c2), (r3, c3), (r4, c4)))
  }
  answer(is-grid-aligned-square(trees(ex), r1, c1, c2), expected: expected)
  [ \ ]
}

#let check-count-grid-aligned-squares(ex, expected) = {
  [Count grid-aligned squares check \ ]
  answer(count-grid-aligned-squares(ex), expected: expected)
  [ \ ]
}

== Single Square

=== Example 1
#let ex11 = "#...#\n.....\n.....\n.....\n#...#\n"
#example-data(ex11)
#check-is-grid-aligned-square(ex11, 0, 0, 2, false)
#check-is-grid-aligned-square(ex11, 0, 0, 4, true)
#check-count-grid-aligned-squares(ex11, 1)

=== Example 2
#let ex12 = ".#..#\n.....\n.....\n.#..#\n.....\n"
#example-data(ex12)
#check-is-grid-aligned-square(ex12, 0, 1, 4, true)
#check-count-grid-aligned-squares(ex12, 1)

=== Example 3
#let ex13 = ".....\n.....\n.##..\n.##..\n.....\n"
#example-data(ex13)
#check-is-grid-aligned-square(ex13, 2, 1, 2, true)
#check-count-grid-aligned-squares(ex13, 1)

=== Example 4
#let ex14 = "#.###\n.##.#\n##.##\n.#.#.\n.##.#\n"
#example-data(ex14)
#check-is-grid-aligned-square(ex14, 1, 1, 4, true)
#check-count-grid-aligned-squares(ex14, 1)

== Two Squares

=== Example 1
#let ex21 = "#..#\n.##.\n.##.\n#..#\n"
#example-data(ex21)
#check-is-grid-aligned-square(ex21, 0, 0, 3, true)
#check-is-grid-aligned-square(ex21, 1, 1, 2, true)
#check-count-grid-aligned-squares(ex21, 2)

=== Example 2
#let ex22 = "#...#\n.....\n..#.#\n.....\n#.#.#\n"
#example-data(ex22)
#check-is-grid-aligned-square(ex22, 0, 0, 4, true)
#check-is-grid-aligned-square(ex22, 2, 2, 4, true)
#check-count-grid-aligned-squares(ex22, 2)

=== Example 3
#let ex23 = "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#\n"
#example-data(ex23)
#check-is-grid-aligned-square(ex23, 0, 0, 4, true)
#check-is-grid-aligned-square(ex23, 2, 2, 6, true)
#check-count-grid-aligned-squares(ex23, 2)

=== Example 4
#let ex24 = ".##..\n.##.#\n.....\n#.##.\n..##.\n"
#example-data(ex24)
#check-count-grid-aligned-squares(ex24, 2)

== More Squares

=== Example 1
#let ex31 = "#.#.#\n.....\n#.#.#\n.....\n#.#.#\n"
#example-data(ex31)
#check-count-grid-aligned-squares(ex31, 5)

=== Example 2
#let ex32 = "#####\n#####\n#####\n#####\n#####\n"
#example-data(ex32)
#check-count-grid-aligned-squares(ex32, 30)

== Input
#check-count-grid-aligned-squares(input, 283)

= Part 2

#let check-is-square(ex, r1, c1, r2, c2, expected) = {
  [==== Square check: top left #r1, #c1, top right #r2, #c2 \ ]
  if expected {
    let ((r3, c3), (r4, c4)) = bottoms(r1, c1, r2, c2)
    example-data(ex, highlights: ((r1, c1), (r2, c2), (r3, c3), (r4, c4)))
  }
  answer(is-square(trees(ex), r1, c1, r2, c2), expected: expected)
  [ \ ]
}

#let check-count-squares(ex, expected) = {
  [==== Count squares check \ ]
  answer(count-squares(ex), expected: expected)
  [ \ ]
}

== Single Square

=== Example 1
#let ex41 = "#...#\n.....\n.....\n.....\n#...#\n"
#example-data(ex41)
#check-is-square(ex41, 0, 0, 0, 4, true)
#check-count-squares(ex41, 1)

=== Example 2
#let ex42 = ".#...\n....#\n.....\n#....\n...#\n"
#example-data(ex42)
#check-is-square(ex42, 0, 1, 1, 4, true)
#check-count-squares(ex42, 1)

=== Example 3
#let ex43 = "..#..\n.....\n#...#\n.....\n..#..\n"
#example-data(ex43)
#check-is-square(ex43, 0, 2, 2, 4, true)
#check-count-squares(ex43, 1)

=== Example 4
#let ex44 = "....#..\n.......\n#......\n.......\n......#\n.......\n..#....\n"
#example-data(ex44)
#check-is-square(ex44, 0, 4, 4, 6, true)
#check-count-squares(ex44, 1)

== More Squares

=== Example 1
#let ex51 = "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#\n"
#example-data(ex51)
#check-is-square(ex51, 0, 0, 0, 3, true)
#check-is-square(ex51, 0, 3, 0, 6, true)
#check-is-square(ex51, 3, 0, 3, 3, true)
#check-is-square(ex51, 3, 3, 3, 6, true)
#check-is-square(ex51, 0, 0, 0, 6, true)
#check-is-square(ex51, 0, 3, 3, 6, true)
#check-is-square(ex51, 0, 0, 3, 3, false)
#check-count-squares(ex51, 6)

=== Example 2
#let ex52 = "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..\n"
#example-data(ex52)
#check-count-squares(ex52, 6)

=== Example 3
#let ex53 = "#.###\n.##.#\n##.##\n.#.#.\n.##.#\n"
#example-data(ex53)
#check-count-squares(ex53, 5)

=== Example 4
#let ex54 = "#######\n#######\n#######\n#######\n#######\n#######\n#######\n"
#example-data(ex54)
#check-count-squares(ex54, 196)

== Input
#answer(count-squares(input), expected: 947)
