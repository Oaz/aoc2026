#import "../shared.typ": *
#import "core.typ": *

#let input = read("input.txt")

#show: aoc-report.with(day: "04", title: "Perilous Pier")


= Part 1

#let ex1 = "rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
"

#let barcodes = lines(ex1)

== Lower Bound

If there are N different colors, then there is at least N instructions

#let check-lower-bound-instruction-number(barcode, expected) = {
  example-data(barcode)
  answer(lower-bound-instruction-number(barcode), expected: expected)
}

#check-lower-bound-instruction-number(barcodes.at(0), 3)
#check-lower-bound-instruction-number(barcodes.at(1), 2)
#check-lower-bound-instruction-number(barcodes.at(2), 3)
#check-lower-bound-instruction-number(barcodes.at(3), 3)
#check-lower-bound-instruction-number(barcodes.at(4), 1)
#check-lower-bound-instruction-number(barcodes.at(5), 1)

== Acceptable Instruction Number

 An acceptable number of instructions N implies that colors (k, k+N, k+2N, ...) have at most one color different from '?' for each k in 0..N-1

#let check-acceptable-instruction-number(barcode, number, expected) = {
  example-data(barcode)
  [Instruction number: #number \ ]
  answer(is-acceptable-instruction-number(barcode, number), expected: expected)
}

#check-acceptable-instruction-number(barcodes.at(0), 3, true)

#check-acceptable-instruction-number(barcodes.at(1), 2, true)

#check-acceptable-instruction-number(barcodes.at(2), 3, false)
#check-acceptable-instruction-number(barcodes.at(2), 4, false)
#check-acceptable-instruction-number(barcodes.at(2), 5, true)

#check-acceptable-instruction-number(barcodes.at(3), 3, false)
#check-acceptable-instruction-number(barcodes.at(3), 4, true)

#check-acceptable-instruction-number(barcodes.at(4), 1, true)

#check-acceptable-instruction-number(barcodes.at(5), 1, true)

== Required Instruction Number

 The required number of instructions is the smallest acceptable number of instructions

#let check-required-instruction-number(barcode, expected) = {
  example-data(barcode)
  answer(required-instruction-number(barcode), expected: expected)
}

#check-required-instruction-number(barcodes.at(0), 3)
#check-required-instruction-number(barcodes.at(1), 2)
#check-required-instruction-number(barcodes.at(2), 5)
#check-required-instruction-number(barcodes.at(3), 4)
#check-required-instruction-number(barcodes.at(4), 1)
#check-required-instruction-number(barcodes.at(5), 1)

== Example 1

#example-data(ex1)
#answer(part1(ex1), expected: 16)

== Input
#answer(part1(input), expected: 7984)

= Part 2

#let ex2 = "rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
"

== Example 2
#example-data(ex2)
#answer(part2(ex2), expected: 16)

== Input
#answer(part2(input), expected: 1999)
