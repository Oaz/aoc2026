#import "../shared.typ": parse-grid, grid-fold

#let trees(input) = grid-fold(parse-grid(input), (), (trees, position, r, c) => {
  let new-row = if c == 0 { () } else { trees.at(-1) }
  let rest = if c == 0 { trees } else { trees.slice(0, -1) }
  rest + (new-row + (position == "#",),)
})

#let trees-positions(positions) = grid-fold(positions, (), (trees, has-tree, r, c) => {
  if has-tree { trees + ((r, c),) } else { trees }
})

#let bottoms(r1, c1, r2, c2) = {
  let c3 = c1 + r1 - r2
  let r3 = r1 + c2 - c1
  let c4 = c2 + r1 - r2
  let r4 = r2 + c2 - c1
  ((r3, c3), (r4, c4))
}

#let is-grid-aligned-square(trees, r1, c1, c2) = {
  let top-row = trees.at(r1, default: ())
  let top-left = top-row.at(c1, default: false)
  let top-right = top-row.at(c2, default: false)
  let ((r3, c3), (r4, c4)) = bottoms(r1, c1, r1, c2)
  let bottom-row = trees.at(r3, default: ())
  let bottom-left = bottom-row.at(c1, default: false)
  let bottom-right = bottom-row.at(c2, default: false)
  top-left and top-right and bottom-left and bottom-right
}

#let count-grid-aligned-squares(input) = {
  let count = 0
  let trees = trees(input)
  for (r, c1) in trees-positions(trees) {
    for (c2, has-top-right-tree) in trees.at(r).enumerate().slice(c1 + 1) {
      if has-top-right-tree and is-grid-aligned-square(trees, r, c1, c2) {
        count += 1
      }
    }
  }
  count
}

#let is-square(trees, r1, c1, r2, c2) = {
  let top-left = trees.at(r1, default: ()).at(c1, default: false)
  let top-right = trees.at(r2, default: ()).at(c2, default: false)
  let ((r3, c3), (r4, c4)) = bottoms(r1, c1, r2, c2)
  if r3 < 0 or c3 < 0 or r4 < 0 or c4 < 0 { return false }
  let bottom-left = trees.at(r3, default: ()).at(c3, default: false)
  let bottom-right = trees.at(r4, default: ()).at(c4, default: false)
  top-left and top-right and bottom-left and bottom-right
}

#let count-squares(input) = {
  let count = 0
  let trees = trees(input)
  let height = trees.len()
  let width = trees.at(0).len()
  for (r1, c1) in trees-positions(trees) {
    if r1 < height - 1 and c1 < width - 1 {
      for (r2, row2) in trees.enumerate().slice(r1) {
        for (c2, has-top-right-tree) in row2.enumerate().slice(c1 + 1) {
          if has-top-right-tree and is-square(trees, r1, c1, r2, c2) {
            count += 1
          }
        }
      }
    }
  }
  count
}

