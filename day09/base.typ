
#import "../shared.typ": *

#let define-tile(tile, candidates: ()) = (type: tile, candidates: candidates)
#let obstruction = define-tile("#")

#let read-board(input) = (grid: lines(input).map(line => line.clusters().map(t => define-tile(t))))

#let fold-over-board(board, acc, action) = {
  let tiles = board.grid
  let height = tiles.len()
  let width = tiles.first().len()
  for y in range(height) {
    let line = tiles.at(y)
    for x in range(width) {
      acc = action(acc, x, y, line.at(x))
    }
  }
  acc
}

#let find-in-board(board, filter) = fold-over-board(
  board,
  (),
  (found, x, y, tile) => {
    if filter(x, y, tile) {
      return found + ((x, y, tile),)
    } else {
      return found
    }
  },
)

#let update-board(board, xy, tile) = {
  let (x0, y0) = xy
  (
    ..board,
    grid: board
      .grid
      .enumerate()
      .map(((y, row)) => if y == y0 {
        row.enumerate().map(((x, t)) => if x == x0 { tile } else { t })
      } else {
        row
      }),
  )
}

#let draw-board(board, highlight: ()) = {
  let visuals = (
    ".": "░",
    "#": "█",
    "F": "┏",
    "7": "┓",
    "L": "┗",
    "J": "┛",
    "-": "━",
    "|": "┃",
  )
  let tiles = board.grid
  return text(size: 16pt, grid(
    columns: tiles.at(0).len(),
    gutter: 1pt,
    fill: (x, y) => if highlight.contains((x, y)) { red },
    ..tiles.flatten().map(tile => [#visuals.at((tile.type))])
  ))
}
