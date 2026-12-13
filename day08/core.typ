#import "../shared.typ": *
#import "../tools/set.typ": *

#let read-parameters(input) = {
  let c = input.match(regex("Seed: (.+)
Password start: (\d+)
Password length: (\d+)")).captures
  return (seed:c.at(0), start:int(c.at(1)), length:int(c.at(2)))
}

#let step(s, n) = s + s.slice(n - 1, count:n).rev()

#let grow(p, need-len) = {
  let a = p.seed
  let n = 1
  while a.len() < need-len {
    a = step(a, n)
    n += 1
  }
  return a
}

#let part1(input) = {
  let p = read-parameters(input)
  let a = grow(p, p.start+p.length)
  return a.slice(p.start - 1, p.start + p.length - 1)
}

#let find-rank(d) = {
  /// The typst compiler thinks that
  /// this is an infinite loop when d is big
  /// see: https://github.com/typst/typst/blob/c190c21639312242ed634ea3192077e22bff484a/crates/typst-eval/src/flow.rs#L10
  ///  let r = d
  ///  let l = 0
  ///  while r >= l + 1 {
  ///    l = l + 1
  ///    r = r - l
  ///  }
  let l = int((calc.sqrt(8 * d + 1) - 1) / 2)
  let r = int(d - l * (l + 1) / 2)
  return (l,r)
}

#let ref-index(m,k) = {
  while k >= m {
    let (l,r) = find-rank(k - m)
    k = 2 * l - r
  }
  return k
}

#let part2(input) = {
  let p = read-parameters(input)
  let s = 100000000000000 + p.start - 1
  range(s, s+p.length)
    .map(i => ref-index(p.seed.len(), i))
    .map(k => p.seed.at(k))
    .join()
}
