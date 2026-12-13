#import "../shared.typ": *
#import "../tools/set.typ": *

#let parse-connections(input) = {
  let connections = (:)
  for line in lines(input) {
    let ids = extract-matches(line, regex("(\d+)"))
    connections.insert(str(ids.at(0)), set-from-array(ids.slice(1)))
  }
  connections
}

#let read-connections(input) = {
  let connections = parse-connections(input)
  for (head, queue) in connections {
    for id in set-to-array(queue) {
      let l = connections.at(id, default: make-set())
      connections.insert(id, set-add(l, head))
    }
  }
  connections
}

#let get-layers(connections) = {
  let remaining = set-from-array(connections.keys())
  let frontier = set-from-array(connections.filter(c => c.len() < 4).keys())
  let layers = (:)
  let layer-id = 0
  while true {
    for f in set-to-array(frontier) {
      layers.insert(f, layer-id)
    }
    layer-id += 1
    remaining = set-difference(remaining, frontier)
    if set-is-empty(remaining) { return layers }
    frontier = set-filter(
      remaining,
      r => not set-is-disjoint(connections.at(r), frontier),
    )
  }
}

#let lights(input) = {
  let connections = read-connections(input)
  let layers = get-layers(connections)
  return (
    connections: connections,
    layers: layers,
  )
}

#let center(input) = {
  lights(input).layers.pairs().sorted(key: ((id, layer)) => layer).rev().at(0).at(0)
}

#let layer-paths-to-corner(lights, start) = {
  let ref-layer = lights.layers.at(start)
  let out-layer = ref-layer - 1
  let follow(previous, current) = {
    let path = (previous, current)
    while true {
      let cs = set-to-array(lights.connections.at(current))
      if cs.map(c => lights.layers.at(c)).filter(l => l == out-layer).len() == 2 {
        return path
      }
      let next = cs.filter(c => c != previous and lights.layers.at(c) == ref-layer).at(0)
      previous = current
      current = next
      path.push(current)
    }
  }
  let sides = set-to-array(lights.connections.at(start)).filter(c => lights.layers.at(c) == ref-layer)
  (follow(start, sides.at(0)), follow(start, sides.at(1)))
}

#let initial-grid(lights) = {
  let (p1-left, p1-right) = layer-paths-to-corner(lights, "1")
  let (p3-down, p3-up) = layer-paths-to-corner(lights, "3")
  let top-row = (p1-left.rev(), p1-right.slice(1)).flatten()
  let last-column = (p3-up.rev(), p3-down.slice(1)).flatten()
  let result = (top-row,)
  for n in last-column.slice(1) {
    let row = range(top-row.len() - 1).map(x => "_")
    row.push(n)
    result.push(row)
  }
  result
}

#let fill-grid(lights, data, until) = {
  let size = data.len()

  let compute-at(d, x, y) = {
    let top = d.at(y - 1).at(x)
    let right = d.at(y).at(x + 1)
    let top-right = d.at(y - 1).at(x + 1)
    let bottom-left = set-to-array(
      set-difference(
        set-intersection(lights.connections.at(top), lights.connections.at(right)),
        make-set(top-right),
      ),
    ).at(0)
    bottom-left
  }
  for x0 in range(0, size - 1).rev() {
    for y in range(1, size - x0) {
      let x = x0 + y - 1
      let id = compute-at(data, x, y)
      data.at(y).at(x) = id
      if until(id) { return (data, (x, y)) }
    }
  }
  for y0 in range(2, size) {
    for x in range(0, size - y0) {
      let y = y0 + x
      let id = compute-at(data, x, y)
      data.at(y).at(x) = id
      if until(id) { return (data, (x, y)) }
    }
  }
  (data, none)
}

#let stop-at-2026(v) = {
  return v == "2026"
}

#let p1 = (x:47, y:30)
#let p3 = (x:56, y:35)

#let draw-lights-grid(data) = {
  let size = data.len()
  let head = range(p3.x + 1 - size, p3.x + 1).map(v => [#v])
  head.insert(0, [])
  let cells = data.enumerate().map(((i, v)) => (([#(p1.y + i)],), v.map(x => [#x])).flatten())
  cells.insert(0, head)

  let alternate(x, y) = {
    let ring = calc.min(x, y, size + 1 - x, size + 1 - y)
    calc.even(ring)
  }

  text(size: 6pt)[
    #grid(
      columns: size + 1,
      gutter: 2pt,
      fill: (x, y) => if x == 0 or y == 0 { luma(180) }
      else if alternate(x,y) { luma(220) } else { none },
      ..cells.flatten(),
    )
  ]
}

