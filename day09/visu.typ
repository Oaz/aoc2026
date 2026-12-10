#import "../shared.typ": *
#import "part1.typ": *
#import "part2.typ": *

#let input = read("input.txt")

#set page(
  width: auto,
  height: auto,
  margin: 1cm,
)
#set text(font: "New Computer Modern", size: 11pt)

#let board = read-board(input)
#draw-board(board)

#pagebreak()

#let board = compute-tiles(board)
#draw-board(board)

#pagebreak()

#let board = compute-all-tiles(board)
#draw-board(board)

