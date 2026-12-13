#import "../shared.typ": *
#import "../tools/a-star.typ": *

#let transpose(a) = array.zip(..a)

#let manhattan(a, b) = calc.abs(a.x - b.x) + calc.abs(a.y - b.y)

#let read-shelter(grid) = {
  let sep = (grid.first().len() * ("#",),)
  grid = sep + grid + sep
  grid = transpose(grid)
  let ids = ()
  let cid = 0
  let nodes-data = ()
  for (y, row) in grid.enumerate() {
    let row-ids = ()
    for (x, cell) in row.enumerate() {
      if cell == "#" {
        row-ids.push(-1)
        continue
      }
      nodes-data.push((
        id: cid,
        xy: (x: x, y: y),
        cell: cell,
      ))
      row-ids.push(cid)
      cid += 1
    }
    ids.push(row-ids)
  }
  let begin = nodes-data.filter(n => n.cell == "@").first()
  let end = nodes-data.filter(n => n.cell == "S").first()
  let nodes = ()
  for id-row in ids {
    for id in id-row {
      if id == -1 { continue }
      let xy = nodes-data.at(id).xy
      let (x, y) = xy
      let neighbors = (
        ids.at(y - 1).at(x),
        ids.at(y + 1).at(x),
        id-row.at(x - 1),
        id-row.at(x + 1),
      ).map(
        id => if id == -1 { none } else { id },
      )
      nodes.push((xy: (x: x, y: y), neighbors: neighbors, score: manhattan(xy, end.xy)))
    }
  }
  (
    width: grid.at(0).len(),
    height: grid.len(),
    begin: (begin.id, manhattan(begin.xy, end.xy)),
    end: end.id,
    ids: ids,
    nodes: nodes,
  )
}

#let read-region(input) = {
  transpose(parse-grid(input))
    .map(
      col => if col.dedup().len() == 1 { () } else { col },
    )
    .split(())
    .filter(
      shelter-grid => shelter-grid.len() > 0,
    )
    .map(shelter-grid => read-shelter(shelter-grid))
}

#let read-lake(input) = {
  input.split(regex("\r?\n\r?\n")).map(txt => read-region(txt))
}

#let shelter-a-star(shelter) = {
  let nodes = shelter.nodes
  a-star(
    shelter.begin,
    index => nodes.at(index).neighbors.filter(n => n != none).map(n => (n, nodes.at(n).score)),
    node-id => node-id == shelter.end,
  )
}

#let distance-to-shelter(shelter) = shelter-a-star(shelter).path.len() - 1
#let distance-to-region(region) = region.map(s => distance-to-shelter(s)).sum()
#let distance-to-lake(lake) = lake.map(r => distance-to-region(r)).product()

#let part1(input) = distance-to-lake(read-lake(input))


#let indexes-at(k, sizes) = {
  let ds = ()
  let rem = k
  for s in sizes.rev() {
    ds.push(calc.rem(rem, s))
    rem = calc.quo(rem, s)
  }
  ds.rev()
}

#let index-of(ds, sizes) = {
  let k = 0
  for (d, s) in array.zip(ds, sizes) {
    k = k * s + d
  }
  k
}

#let fusion(sizes, xs) = (
  index-of(xs.map(x => x.first()), sizes),
  calc.max(..xs.map(x => x.last())),
)

#let shelter-data(shelter) = {
  let size = shelter.nodes.len()
  let scores = size * (int.max,)
  scores.at(shelter.end) = 0
  let q = (shelter.end,)
  while q.len() > 0 {
    let u = q.pop()
    for v in shelter.nodes.at(u).neighbors {
      if v != none and scores.at(v) == int.max {
        scores.at(v) = scores.at(u) + 1
        q.insert(0, v)
      }
    }
  }
  let indexed-nodes = shelter.nodes.enumerate()
  let neighbors = indexed-nodes.map(
    ((idx, node)) => node.neighbors.map(n => if n == none { idx } else { n }).map(k => (k, scores.at(k))),
  )
  let begin-id = shelter.begin.first()
  (size: size, scores: scores, neighbors: neighbors, begin:(begin-id,scores.at(begin-id)))
}

#let r-neighbor(rsd, idx) = {
  let current-robots = indexes-at(idx, rsd.size)
  let by-robot-by-direction = current-robots.enumerate().map(((s, i)) => rsd.neighbors.at(s).at(i))
  let by-direction-by-robot = transpose(by-robot-by-direction)
  return by-direction-by-robot.map(dir => fusion(rsd.size, dir)).filter(n => n.first() != idx).dedup()
}

#let dict-of-arrays(array-of-dicts) = {
  if array-of-dicts.len() == 0 { return (:) }
  let keys = array-of-dicts.first().keys()
  let result = (:)
  for key in keys {
    result.insert(key, array-of-dicts.map(d => d.at(key)))
  }
  result
}

#let region-a-star(region) = {
  let rsd = dict-of-arrays(region.map(s => shelter-data(s)))
  let end = index-of(region.map(s => s.end), rsd.size)
  a-star(
    fusion(rsd.size, rsd.begin),
    index => r-neighbor(rsd, index),
    node-id => node-id == end,
  )
}

#let broadcast-distance-to-region(region) = region-a-star(region).path.len() - 1
#let broadcast-distance-to-lake(lake) = lake.map(r => broadcast-distance-to-region(r)).product()

#let part2(input) = broadcast-distance-to-lake(read-lake(input))
