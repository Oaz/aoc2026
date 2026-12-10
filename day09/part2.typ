#import "base.typ": *
#import "part1.typ": compute-tiles, compute-time

#let track = (
  deltas: ((0, 1), (0, -1), (1, 0), (-1, 0)),
  follow: (
    "|": (0, 1, none, none, 0),
    "-": (none, none, 2, 3, 2),
    "F": (none, 2, none, 0, 0),
    "J": (3, none, 1, none, 1),
    "L": (2, none, none, 1, 1),
    "7": (none, 3, 0, none, 0),
  ),
)
#let get-circuit(grid, x0, y0) = {
  let circuit = ()
  let (x, y) = (x0, y0)
  let type = grid.at(y).at(x).type
  let direction = track.follow.at(type).at(4)
  let state = ((x, y), type, direction)
  while true {
    for dummy in range(10000) {
      circuit.push((x, y))
      let delta = track.deltas.at(direction)
      x += delta.at(0)
      y += delta.at(1)
      type = grid.at(y).at(x).type
      if type == "." { return (found: false, error: false, circuit: circuit) }
      if x == x0 and y == y0 { return (found: true, error: false, circuit: circuit) }
      let new-direction = track.follow.at(type).at(direction)
      let new-state = ((x, y), type, new-direction)
      if new-direction == none {
        return (found: false, error: true, circuit: circuit)
      }
      direction = new-direction
      state = new-state
    }
  }
}

#let try-hole(board, hole, c-index) = {
  let (x, y, tile) = hole
  board = compute-tiles(update-board(
    board,
    (x, y),
    define-tile(tile.candidates.at(c-index - 1), candidates: ()),
  ))
  let test-tiles = board.all-new-tiles
  while test-tiles.len() > 0 {
    let (x, y, tile) = test-tiles.pop()
    let (found, error, circuit) = get-circuit(board.grid, x, y)
    if found or error { return (..board, error: error, circuit: circuit) }
  }
  (..board, error: false, circuit: ())
}

#let remove-obsolete-holes(holes, board) = {
  let nt = board.all-new-tiles.map(((x, y, _)) => (x, y))
  holes.filter(((x, y, _)) => not nt.contains((x, y)))
}

#let expand-tiles(board, holes, ssl) = {
  let skipped = ()
  while true {
    if holes.len() == 0 { return (..board, success: false, skipped: skipped) }
    let hole = holes.pop()
    let board1 = try-hole(board, hole, 1)
    if board1.circuit.len() == ssl { return (..board1, success: true) }
    let board2 = try-hole(board, hole, 2)
    if board2.circuit.len() == ssl { return (..board2, success: true) }
    if board1.error and board2.error {
      panic("Oh no!")
    }
    if board1.circuit.len() == 0 {
      if board2.circuit.len() == 0 {
        skipped.push(hole)
        continue
      } else {
        board = board1
      }
    } else {
      if board2.circuit.len() == 0 {
        board = board2
      } else {
        panic("No solution")
      }
    }
    holes = remove-obsolete-holes(holes, board)
  }
}

#let best-holes(board) = find-in-board(
  board,
  (x, y, t) => t.type == "." and t.candidates.len() == 2,
)

#let single-circuit-length(board) = (
  board
    .grid
    .flatten()
    .filter(
      tile => tile.type != obstruction.type,
    )
    .len()
)

#let compute-all-tiles(board) = {
  let ssl = single-circuit-length(board)
  board = compute-tiles(board)
  while true {
    let holes = best-holes(board)
    if holes.len() == 0 {
      panic("Not supported")
    }
    while holes.len() > 0 {
      let hcount = holes.len()
      board = expand-tiles(board, holes, ssl)
      if board.success { return board }
      holes = board.skipped
      if hcount == holes.len() { break }
    }
  }
}

#let part2(input) = compute-time(compute-all-tiles(read-board(input)))
