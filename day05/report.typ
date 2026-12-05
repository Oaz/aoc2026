#import "../shared.typ": *
#import "core.typ": *

#let input = read("input.txt")

#show: aoc-report.with(day: "05", title: "Rhythmic Factory")

= Part 1

== Button operations

=== Simple digit
#answer(parse-button("2")(0), expected: 2)
#answer(parse-button("4")(12), expected: 124)
#answer(parse-button("9")(336), expected: 3369)

=== Multiplication
#answer(parse-button("*2")(0), expected: 0)
#answer(parse-button("*4")(12), expected: 48)
#answer(parse-button("*9")(336), expected: 3024)

=== Division
#answer(parse-button("/2")(0), expected: 0)
#answer(parse-button("/4")(12), expected: 3)
#answer(parse-button("/9")(336), expected: 37)

=== Replace digit
#answer(parse-button("1->9")(0), expected: 0)
#answer(parse-button("1->9")(34), expected: 34)
#answer(parse-button("1->9")(12), expected: 92)
#answer(parse-button("3->5")(36373), expected: 56575)

=== Octal conversion
#answer(parse-button("oct")(0), expected: 0)
#answer(parse-button("oct")(12), expected: 14)
#answer(parse-button("oct")(336), expected: 520)

=== Backspace
#answer(parse-button("bksp")(0), expected: 0)
#answer(parse-button("bksp")(12), expected: 1)
#answer(parse-button("bksp")(336), expected: 33)


== Example 1
#let ex1 = "[9] [*9] [/2] [1->9] [oct] [bksp]"
#example-data(ex1)

=== Extract buttons values
#answer(button-texts(ex1), expected: ("9", "*9", "/2", "1->9", "oct", "bksp"))

=== Push buttons


#let check-push-buttons(pushed, expected) = {
  let all-texts = button-texts(ex1)
  let buttons = buttons(ex1)

  let texts = button-texts(pushed)
  example-data(repr(texts))

  let indexes = texts.map(t => all-texts.position(x => x == t))
  answer(
    indexes.fold(0, (result,index) => buttons.at(index)(result)),
    expected: expected
  )
}

#check-push-buttons("", 0)
#check-push-buttons("[9][oct][bksp]", 1)
#check-push-buttons("[9][/2][/2]", 2)
#check-push-buttons("[9][/2]", 4)
#check-push-buttons("[9][oct][/2]", 5)
#check-push-buttons("[9][*9][bksp]", 8)
#check-push-buttons("[9]", 9)
#check-push-buttons("[9][oct]", 11)
#check-push-buttons("[9][oct][oct]", 13)
#check-push-buttons("[9][/2][*9]", 36)
#check-push-buttons("[9][*9][/2]", 40)
#check-push-buttons("[9][9][/2]", 49)
#check-push-buttons("[9][*9]", 81)
#check-push-buttons("[9][*9][1->9]", 89)
#check-push-buttons("[9][9]", 99)
#check-push-buttons("[9][oct][9]", 119)
#check-push-buttons("[9][*9][oct]", 121)
#check-push-buttons("[9][9][oct]", 143)
#check-push-buttons("[9][*9][*9]", 729)
#check-push-buttons("[9][*9][9]", 819)
#check-push-buttons("[9][9][*9]", 891)
#check-push-buttons("[9][9][9]", 999)

=== 3 button presses

#answer(
  possible-results(ex1, (result,iteration) => iteration <= 3).sorted(),
  expected: (
    0,
    1,
    2,
    4,
    5,
    8,
    9,
    11,
    13,
    36,
    40,
    49,
    81,
    89,
    99,
    119,
    121,
    143,
    729,
    819,
    891,
    999,
  )
)

#answer(part1(ex1), expected: 4268)


== Input
#answer(part1(input), expected: 29137)

= Part 2

== Example 1
#answer(part2(ex1), expected: 35332647)

== Input
#answer(part2(input), expected: 39690633)

== Graphical representations

#let graphic(input) = {
  [\ #input]
  let results = possible-results(input, (result,iteration) => result < 10000).sorted()
  let grid-data = range(10000).map(n => int(results.contains(n))).chunks(100)
  colored-grid(grid-data, (white, black), cell-size: 0.8mm)
}

#grid(
  columns: 2,
  gutter: 5mm,
  graphic(ex1),
  graphic(input)
)

