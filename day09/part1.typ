#import "../tools/set.typ": *
#import "base.typ": *

#let d-compatible = make-set("..", ".#", "#.", ".|", "|.", ".-", "-.", ".F", "F.", ".7", "7.", ".L", "L.", ".J", "J.")

#let v-compatible = set-union(d-compatible, set-from-array(
  (
    ("--", "-F", "-7", "-#"),
    ("||", "|L", "|J"),
    ("F|", "FL", "FJ"),
    ("L-", "LF", "L7", "L#"),
    ("7|", "7L", "7J"),
    ("J-", "JF", "J7", "J#"),
    ("#-", "#F", "#7", "##"),
  ).flatten(),
))

#let h-compatible = set-union(d-compatible, set-from-array(
  (
    ("--", "-7", "-J"),
    ("||", "|F", "|L", "|#"),
    ("F-", "F7", "FJ"),
    ("L-", "L7", "LJ"),
    ("7|", "7F", "7L", "7#"),
    ("J|", "JF", "JL", "J#"),
    ("#|", "#F", "#L", "##"),
  ).flatten(),
))

#let make-tile-template(char) = {
  let inferable = ("F", "7", "L", "J", "|", "-")
  return (
    char: char,
    maybe-top: set-from-array(inferable.filter(k => set-has(v-compatible, k + char))),
    maybe-bottom: set-from-array(inferable.filter(k => set-has(v-compatible, char + k))),
    maybe-left: set-from-array(inferable.filter(k => set-has(h-compatible, k + char))),
    maybe-right: set-from-array(inferable.filter(k => set-has(h-compatible, char + k))),
  )
}

#let kinds = ("#", ".", "F", "7", "L", "J", "|", "-")

#let tile-templates = (
  kinds.map(char => (char, make-tile-template(char))).to-dict()
)


#let make-tile-pattern(top, bottom, left, right) = {
  let candidates = set-intersection(
    set-intersection(
      tile-templates.at(top).maybe-bottom,
      tile-templates.at(bottom).maybe-top,
    ),
    set-intersection(
      tile-templates.at(left).maybe-right,
      tile-templates.at(right).maybe-left,
    ),
  )
  candidates = set-to-array(candidates)
  if candidates.len() == 1 {
    return define-tile(candidates.at(0))
  } else {
    return define-tile(".", candidates:candidates)
  }
}

#let tile-patterns = {
  let patterns = (:)
  for top in kinds {
    for bottom in kinds {
      for left in kinds {
        for right in kinds {
          let inferred = make-tile-pattern(top,bottom,left,right)
          if inferred != none {
            patterns.insert(top+bottom+left+right, inferred)
          }
        }
      }
    }
  }
  patterns
}

#let infer-tiles(board) = {
  let grid = board.grid
  let height = grid.len()
  let width = grid.first().len()
  let new-grid = ()
  let new-tiles = ()
  let o-line = range(width).map(c => obstruction)
  let previous-line = o-line
  let current-line = grid.first()
  for y in range(height) {
    let next-line = grid.at(y + 1, default: o-line)
    let new-line = ()
    let left = obstruction
    let current = current-line.at(0)
    for x in range(width) {
      let right = current-line.at(x + 1, default: obstruction)
      if current.type == "." {
        let top = previous-line.at(x)
        let bottom = next-line.at(x)
        let pattern = top.type + bottom.type + left.type + right.type
        let inferred = tile-patterns.at(pattern)
        new-line.push(inferred)
        if inferred.type != "." {
          new-tiles.push((x, y, inferred))
        }
      } else {
        new-line.push(current)
      }
      left = current
      current = right
    }
    new-grid.push(new-line)
    previous-line = current-line
    current-line = next-line
  }
  (..board, grid: new-grid, new-tiles: new-tiles)
}

#let time-table = (
  "|": 2,
  "-": 3,
  "F": 5,
  "7": 7,
  "L": 11,
  "J": 13,
  "#": 0,
  ".": 0,
)

#let compute-time(board) = fold-over-board(
  board,
  0,
  (time, x, y, tile) => {
    let time-tile = time-table.at(tile.type)
    let position-factor = 1000 * x + y + 1
    return time + time-tile * position-factor
  },
)

#let compute-tiles(board) = {
  let all-new-tiles = ()
  while true {
    board = infer-tiles(board)
    if board.new-tiles.len() == 0 {
      return (..board, all-new-tiles: all-new-tiles)
    }
    all-new-tiles += board.new-tiles
  }
}

#let part1(input) = compute-time(compute-tiles(read-board(input)))
