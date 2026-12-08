#import "../shared.typ": *
#import "core.typ": *

#let input = read("input.txt")

#show: aoc-report.with(day: "07", title: "Lava Flows")

= Part 1

#let ex1 = "A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B"

#example-data(ex1)

== Parse rules
#answer(parse-rules(ex1), expected: (
  A: make-rule("set", (), arg: (10606, 13707)),
  B: make-rule("add", ("A",), arg: (17, -161)),
  C: make-rule("add", ("D",), arg: (-91, 60)),
  E: make-rule("set", (), arg: (10379, 13888)),
  G: make-rule("add", ("H",), arg: (0, 0)),
  SHOVEL: make-rule("mid", ("F", "C")),
  F: make-rule("set", (), arg: (9960, 13817)),
  D: make-rule("mid", ("E", "B")),
))

== Example 1
#answer(part1(ex1), expected: (10185, 13797))

== Input
#answer(part1(input), expected: (10473, 16877))

= Part 2

== Shared pairs

#answer(find-common-pairs(((1, 2), (3, 4), (2, 5), (6, 7), (4, 8))), expected: ((1, 5), (3, 8)))
#answer(find-common-pairs(((1, 2), (1, 3), (2, 3))), expected: ((1, 2), (1, 3), (2, 3)))
#answer(find-common-pairs((("FOO", "QIX"), ("FOO", "BAR"))), expected: (("BAR", "QIX"),))
#answer(find-common-pairs((("FOO", "BAR"), ("QIX", "FOO"))), expected: (("BAR", "QIX"),))
#answer(find-common-placed-pairs((("FOO", "QIX"), ("FOO", "BAR"))), expected: (("BAR", "QIX"),))
#answer(find-common-placed-pairs((("QIX", "FOO"), ("BAR", "FOO"))), expected: (("BAR", "QIX"),))
#answer(find-common-placed-pairs((("FOO", "BAR"), ("QIX", "FOO"))), expected: ())

== Shared deltas

#let sd-rules = parse-extended-rules("FOO is +137,-36 from QIX
BAR is +137,-36 from QIX
")
#answer(sd-rules)

#pagebreak()
== Multi rules

#let ex2 = "X is +137,+36 from TBC
MJ is -153,+197 from TBC
WG is between MJ and SGKTGN
WG is between WHGV and SGKTGN
WG is between FRF and HBDB
HBDB is at 19000,20000
RD is between NC and FRF
RD is between NC and WDJ
WDJ is -218,+42 from WHGV
WHGV is between BGH and HMVKGB
BGH is -106,+77 from RDP
CQCMFC is +106,-77 from HMVKGB
RFNW is between CQCMFC and RDP
RFNW is at 30106,30923
"

#example-data(ex2)

#let check-eval-single(items, expected) = {
  let rules = parse-extended-rules(ex2)
  let values = (:)
  for i in items {
    let (e, o, v) = eval-single(values, i, rules.at(i))
    values = v
  }
  answer(values, expected: expected)
}

#check-eval-single(
  (
    "RFNW",
    "WHGV",
    "HBDB",
    "WDJ",
    "FRF",
    "WG",
    "SGKTGN",
    "MJ",
    "TBC",
    "X",
  ),
  (
    RFNW: (30106, 30923),
    WHGV: (30000, 31000),
    HBDB: (19000, 20000),
    WDJ: (29782, 31042),
    FRF: (29782, 31042),
    WG: (24391.0, 25521.0),
    SGKTGN: (18782.0, 20042.0),
    MJ: (30000.0, 31000.0),
    TBC: (30153.0, 30803.0),
    X: (30290.0, 30839.0),
  ),
)

#answer(eval-all(ex2, report: full-debug-eval-report), expected: none)

== Input
#answer(eval-all(input, report: short-debug-eval-report))

#answer(part2(input), expected:(12939,11091))
