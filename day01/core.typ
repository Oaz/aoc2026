#import "../shared.typ": ints

#let counting(list) = {
  let counts = (:)
  for x in list {
    let k = str(x)
    counts.insert(k, (if k in counts { counts.at(k) } else { 0 }) + 1)
  }
  counts
}

#let sorted-by-count(list) = counting(list).pairs().sorted(key: pair => pair.at(1)).map(pair => int(pair.at(0)))

#let mul(list) = list.fold(1, (result, n) => result * n)

#let part1(input) = {
  let top3 = sorted-by-count(ints(input)).rev().slice(0,3)
  mul(top3)
}

#let part2(input) = {
  let bottom3 = sorted-by-count(ints(input)).slice(0,3)
  mul(bottom3)
}
