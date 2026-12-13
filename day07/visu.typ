#import "../shared.typ": *
#import "../tools/set.typ": *
#import "core.typ": *
#import "@preview/fast-layout:0.1.0": layout
#import "@preview/cetz:0.5.2"

#set page(width: auto, height: auto)

// DATA

#let input = read("input.txt")
#let rules = parse-extended-rules(input)
#let nodes = rules.keys()
#let node-ids = nodes.enumerate().map(p => p.rev()).to-dict()

#let edges = (
  rules
    .pairs()
    .map(
      ((l, rs)) => rs
        .filter(r => r.op != "ext" and r.op != "addb" and r.op != "alias")
        .map(
          r => r.deps.map(d => (node-ids.at(l), node-ids.at(d))),
        )
        .fold((), (a, x) => a + x),
    )
).fold((), (a, x) => a + x)

#let values = eval-all(input)

#let find-connected-nodes(start) = {
  let selected = make-set(node-ids.at(start))
  let count = -1
  while set-len(selected) > count {
    count = set-len(selected)
    for (n, m) in edges {
      if set-has(selected, n) { selected = set-add(selected, m) }
      if set-has(selected, m) { selected = set-add(selected, n) }
    }
  }
  selected
}

// GRAPH LAYOUT

#let draw-graph(edges, highlight) = {
  let used-nodes-idx = edges.flatten().dedup()
  let used-nodes-tol = used-nodes-idx.enumerate().map(((l, g)) => (str(g), l)).to-dict()
  let local-edges = edges.map(((n, m)) => (used-nodes-tol.at(str(n)), used-nodes-tol.at(str(m))))
  let used-nodes = used-nodes-idx.map(i => nodes.at(i))

  let points = layout(
    used-nodes-idx.len(),
    local-edges,
    algorithm: "stress",
    stress-method: "sgd",
    iterations: 100,
    seed: 1,
  ).positions

  cetz.canvas(length: 5cm, {
    import cetz.draw: *
    let color(item) = {
      if highlight.contains(item) {
        return red
      } else if values.at(item, default: none) == none {
        return white
      } else {
        return luma(200)
      }
    }
    for (i, point) in points.enumerate() {
      let item = used-nodes.at(i)
      circle(point, radius: 1cm, name: "node-" + str(i), fill: color(item))
      content(point, text(10pt, item)) // Place data at node center
    }
    for (a, b) in local-edges {
      line("node-" + str(a), "node-" + str(b), mark: (end: ">", scale: 2))
    }
  })
}

// PAGES

#let shovel-nodes = find-connected-nodes("SHOVEL")
#draw-graph(edges.filter(((n, m)) => set-has(shovel-nodes, n) or set-has(shovel-nodes, m)), ("SHOVEL",))
#pagebreak()
#draw-graph(edges.filter(((n, m)) => not set-has(shovel-nodes, n)), ("X",))
