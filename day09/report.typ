#import "base.typ": *
#import "part1.typ": infer-tiles, compute-tiles, compute-time, part1
#import "part2.typ": best-holes, try-hole, remove-obsolete-holes, part2

#let input = read("input.txt")

#show: aoc-report.with(day: "09", title: "Peaceful Parlor")
#show grid: set block(breakable: false)

= Part 1

== Templates

== Example 1
#let ex1 = "...#..
......
F...F.
L..7..
......
...#..
"

#example-data(ex1)
#let tiles1 = read-board(ex1)
#draw-board(tiles1)
#let tiles1 = infer-tiles(tiles1)
#draw-board(tiles1)
#let tiles1 = infer-tiles(tiles1)
#draw-board(tiles1)

#answer(compute-time(tiles1), expected: 290521)
#answer(part1(ex1), expected: 290521)

== Example 2
#let ex2 = "F-7
|#|
L-J
"

#example-data(ex2)
#let tiles = read-board(ex2)
#draw-board(tiles)

#answer(compute-time(tiles), expected: 50104)

#answer(part1(ex2), expected: 50104)

== Example 3
#let ex3 = "..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
"

#example-data(ex3)
#let tiles = read-board(ex3)
#draw-board(tiles)
#let tiles = infer-tiles(tiles)
#draw-board(tiles)
#let tiles = infer-tiles(tiles)
#draw-board(tiles)
#let tiles = infer-tiles(tiles)
#draw-board(tiles)
#let tiles = infer-tiles(tiles)
#draw-board(tiles)
#let tiles = infer-tiles(tiles)
#draw-board(tiles)
#let tiles = infer-tiles(tiles)
#draw-board(tiles)
#let tiles = infer-tiles(tiles)
#draw-board(tiles)
#let tiles3 = infer-tiles(tiles)
#draw-board(tiles)

#answer(compute-time(tiles3), expected: 1853455)

#answer(part1(ex3), expected: 1853455)

== Input

#answer(part1(input), expected: 7987168531)

#pagebreak()

= Part 2

== Example 1

#let board1 = compute-tiles(read-board(ex1))
#draw-board(board1)

We target holes with only 2 candidates
#let holes1 = best-holes(board1)
#draw-board(board1, highlight:(holes1.map(((x,y,t)) => (x,y))))

#let hole1 = holes1.pop()
Processing hole #hole1 \
One candidate causes a short circuit
#let board1a = try-hole(board1, hole1, 1)
#draw-board(board1a, highlight:board1a.circuit)
But the other is good
#let board1b = try-hole(board1, hole1, 2)
#draw-board(board1b, highlight:board1b.circuit)
#let holes1 = remove-obsolete-holes(holes1, board1b)
#let board1 = board1b

Remaining holes
#draw-board(board1, highlight:(holes1.map(((x,y,t)) => (x,y))))

#let hole1 = holes1.pop()
Processing hole #hole1 \
One candidate causes a short circuit
#let board1a = try-hole(board1, hole1, 2)
#draw-board(board1a, highlight:board1a.circuit)
But the other is good
#let board1b = try-hole(board1, hole1, 1)
#draw-board(board1b, highlight:board1b.circuit)
#let holes1 = remove-obsolete-holes(holes1, board1b)
#let board1 = board1b

Remaining holes
#draw-board(board1, highlight:(holes1.map(((x,y,t)) => (x,y))))

#let hole1 = holes1.pop()
Processing hole #hole1 \
One candidate causes a short circuit
#let board1a = try-hole(board1, hole1, 2)
#draw-board(board1a, highlight:board1a.circuit)
But the other is good
#let board1b = try-hole(board1, hole1, 1)
#draw-board(board1b, highlight:board1b.circuit)
#let holes1 = remove-obsolete-holes(holes1, board1b)
#let board1 = board1b

Remaining holes
#draw-board(board1, highlight:(holes1.map(((x,y,t)) => (x,y))))

#let hole1 = holes1.pop()
Processing hole #hole1 \
One candidate provides the biggest circuit
#let board1a = try-hole(board1, hole1, 1)
#draw-board(board1a, highlight:board1a.circuit)

#answer(part2(ex1), expected: 662985)

== Example 3

#let board3 = compute-tiles(read-board(ex3))
#draw-board(board3)

We target holes with only 2 candidates
#let holes3 = best-holes(board3)
#draw-board(board3, highlight:(holes3.map(((x,y,t)) => (x,y))))

#let hole3 = holes3.pop()
Processing hole #hole3 \
One candidate causes a short circuit
#let board3b = try-hole(board3, hole3, 2)
#draw-board(board3b, highlight:board3b.circuit)
But the other is good
#let board3a = try-hole(board3, hole3, 1)
#draw-board(board3a, highlight:board3a.circuit)
#let holes3 = remove-obsolete-holes(holes3, board3a)
#let board3 = board3a

Remaining holes
#draw-board(board3, highlight:(holes3.map(((x,y,t)) => (x,y))))

#let hole3 = holes3.pop()
Processing hole #hole3 \
One candidate causes a short circuit
#let board3b = try-hole(board3, hole3, 2)
#draw-board(board3b, highlight:board3b.circuit)
But the other is good
#let board3a = try-hole(board3, hole3, 1)
#draw-board(board3a, highlight:board3a.circuit)
#let holes3 = remove-obsolete-holes(holes3, board3a)
#let board3 = board3a

Remaining holes
#draw-board(board3, highlight:(holes3.map(((x,y,t)) => (x,y))))

#let hole3 = holes3.pop()
Processing hole #hole3 \
One candidate causes a short circuit
#let board3a = try-hole(board3, hole3, 1)
#draw-board(board3a, highlight:board3a.circuit)
But the other is good
#let board3b = try-hole(board3, hole3, 2)
#draw-board(board3b, highlight:board3b.circuit)
#let holes3 = remove-obsolete-holes(holes3, board3b)
#let board3 = board3b

Remaining holes
#draw-board(board3, highlight:(holes3.map(((x,y,t)) => (x,y))))

#let hole3 = holes3.pop()
Processing hole #hole3 \
No candidate causes a short circuit : hole is skipped for later
#holes3.insert(0,hole3)

#let hole3 = holes3.pop()
Processing hole #hole3 \
One candidate causes a short circuit
#let board3a = try-hole(board3, hole3, 1)
#draw-board(board3a, highlight:board3a.circuit)
But the other is good
#let board3b = try-hole(board3, hole3, 2)
#draw-board(board3b, highlight:board3b.circuit)
#let holes3 = remove-obsolete-holes(holes3, board3b)
#let board3 = board3b

Remaining holes
#draw-board(board3, highlight:(holes3.map(((x,y,t)) => (x,y))))

#let hole3 = holes3.pop()
Processing hole #hole3 \
One candidate causes a short circuit
#let board3a = try-hole(board3, hole3, 1)
#draw-board(board3a, highlight:board3a.circuit)
But the other is good
#let board3b = try-hole(board3, hole3, 2)
#draw-board(board3b, highlight:board3b.circuit)
#let holes3 = remove-obsolete-holes(holes3, board3b)
#let board3 = board3b

Remaining holes
#draw-board(board3, highlight:(holes3.map(((x,y,t)) => (x,y))))

#let hole3 = holes3.pop()
Processing hole #hole3 \
One candidate causes a short circuit
#let board3a = try-hole(board3, hole3, 1)
#draw-board(board3a, highlight:board3a.circuit)
But the other is good
#let board3b = try-hole(board3, hole3, 2)
#draw-board(board3b, highlight:board3b.circuit)
#let holes3 = remove-obsolete-holes(holes3, board3b)
#let board3 = board3b

Remaining holes
#draw-board(board3, highlight:(holes3.map(((x,y,t)) => (x,y))))

#let hole3 = holes3.pop()
Processing hole #hole3 \
One candidate provides the biggest circuit
#let board3a = try-hole(board3, hole3, 1)
#draw-board(board3a, highlight:board3a.circuit)

#answer(part2(ex3), expected: 2663193)


== Input

#answer(part2(input), expected: 8759582636)

