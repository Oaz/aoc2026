// a-star.typ — A* search, in-place rewrite.
//
//   a-star(start, get-neighbors, is-goal)
//     start:         (start-node, h(start-node))
//     get-neighbors: node-id -> array of (neighbor-id, h(neighbor)) pairs,
//                    every edge has cost 1
//     is-goal:       node-id -> bool
//   Returns (path: (start, .., goal)) or () when no path exists.
//
#let a-star(start, get-neighbors, is-goal) = {
  let (start-node, start-heuristic) = start
  let g-score = (:)
  let came-from = (:)

  // Binary heap of (f, push-counter, g, node), ordered by (f, counter).
  // The counter breaks ties in insertion order and keeps entries unique.
  let heap = ()
  let counter = 0

  g-score.insert(str(start-node), 0)
  heap.push((start-heuristic, counter, 0, start-node))
  counter += 1

  while true {
    for _ in range(10000) {
      // trick the typst compiler which limits while loops to 10k
      if heap.len() == 0 { return () }
      // --- pop the root, in place ---
      let entry = heap.at(0)
      heap.at(0) = heap.at(heap.len() - 1)
      let _ = heap.pop()
      // sift-down
      let m = heap.len()
      let i = 0
      while true {
        let l = 2 * i + 1
        let r = 2 * i + 2
        let best = i
        if l < m {
          if (
            heap.at(l).at(0) < heap.at(best).at(0)
              or (
                heap.at(l).at(0) == heap.at(best).at(0) and heap.at(l).at(1) < heap.at(best).at(1)
              )
          ) { best = l }
        }
        if r < m {
          if (
            heap.at(r).at(0) < heap.at(best).at(0)
              or (
                heap.at(r).at(0) == heap.at(best).at(0) and heap.at(r).at(1) < heap.at(best).at(1)
              )
          ) { best = r }
        }
        if best == i { break }
        let t = heap.at(i)
        heap.at(i) = heap.at(best)
        heap.at(best) = t
        i = best
      }

      let (_f, _id, g, node) = entry

      // Stale: a strictly better g was recorded since this was pushed.
      if g != g-score.at(str(node), default: none) { continue }

      if is-goal(node) {
        let path = (node,)
        while node != start-node {
          node = came-from.at(str(node))
          path.push(node)
        }
        return (path: path.rev())
      }

      for (neighbor, heuristic) in get-neighbors(node) {
        let tentative = g + 1
        if tentative < g-score.at(str(neighbor), default: int.max) {
          g-score.insert(str(neighbor), tentative)
          came-from.insert(str(neighbor), node)
          heap.push((tentative + heuristic, counter, tentative, neighbor))
          counter += 1
          // sift-up
          let i = heap.len() - 1
          while i > 0 {
            let p = calc.floor((i - 1) / 2)
            if (
              heap.at(i).at(0) < heap.at(p).at(0)
                or (
                  heap.at(i).at(0) == heap.at(p).at(0) and heap.at(i).at(1) < heap.at(p).at(1)
                )
            ) {
              let t = heap.at(i)
              heap.at(i) = heap.at(p)
              heap.at(p) = t
              i = p
            } else { break }
          }
        }
      }
    }
  }
}
