#import "../shared.typ": *
#import "../tools/set.typ": *

#let make-rule(op, deps, arg: none) = (op: op, deps: deps, arg: arg)

#let parse-rule(row) = {
  let c = row
    .match(
      regex(
        "(([A-Z]+) is at ([0-9]+),([0-9]+)|([A-Z]+) is (.[0-9]+),(.[0-9]+) from ([A-Z]+)|([A-Z]+) is between ([A-Z]+) and ([A-Z]+))",
      ),
    )
    .captures
  let xy(i) = (int(c.at(i)), int(c.at(i + 1)))
  if c.at(1) != none {
    return (c.at(1), make-rule("set", (), arg: xy(2)))
  } else if c.at(4) != none {
    return (c.at(4), make-rule("add", (c.at(7),), arg: xy(5)))
  } else {
    return (c.at(8), make-rule("mid", (c.at(9), c.at(10))))
  }
}

#let is-add-rule(r) = r == "add" or r == "addb" or r == "addm"

#let eval-single(values, item, ruleset) = {
  for rule in ruleset {
    if rule.op == "set" {
      values.insert(item, rule.arg)
      return (true, rule.op, values)
    } else {
      let deps = set-from-array(rule.deps)
      let can-compute = set-is-subset(deps, values)
      if can-compute {
        let read(i) = values.at(rule.deps.at(i))
        if is-add-rule(rule.op) {
          let (x1, y1) = read(0)
          let (x2, y2) = rule.arg
          values.insert(item, (x1 + x2, y1 + y2))
        } else if rule.op == "mid" {
          let (x1, y1) = read(0)
          let (x2, y2) = read(1)
          values.insert(item, ((x1 + x2) / 2, (y1 + y2) / 2))
        } else if rule.op == "ext" {
          let (xm, ym) = read(0)
          let (x2, y2) = read(1)
          values.insert(item, (2 * xm - x2, 2 * ym - y2))
        } else if rule.op == "alias" {
          let a = read(0)
          values.insert(item, a)
        }
        return (true, rule.op, values)
      }
    }
  }
  return (false, none, values)
}

#let parse-rules(input) = {
  let rules = (:)
  for row in lines(input) {
    let (target, rule) = parse-rule(row)
    rules.insert(target, rule)
  }
  rules
}

#let eval-rules(input, target) = {
  let rules = parse-rules(input)
  let queue = (target,)
  let values = (:)
  while queue.len() > 0 {
    let var = queue.pop()
    let rule = rules.at(var)

    let (computed, op, new-values) = eval-single(values, var, (rule,))
    if computed {
      values = new-values
    } else {
      queue.push(var)
      for dep in rule.deps { queue.push(dep) }
    }
  }
  values.at(target)
}

#let part1(input) = eval-rules(input, "SHOVEL")

#let find-common-pairs(pairs) = {
  let result = ()
  for i in range(pairs.len()) {
    for j in range(i + 1, pairs.len()) {
      let (a0, b0) = pairs.at(i)
      let (a1, b1) = pairs.at(j)
      let common = (
        if a0 == a1 { (b0, b1) } else { none },
        if a0 == b1 { (b0, a1) } else { none },
        if b0 == a1 { (a0, b1) } else { none },
        if b0 == b1 { (a0, a1) } else { none },
      ).filter(x => x != none)
      if common.len() > 0 {
        let p = common.first()
        result.push(if p.at(0) > p.at(1) { (p.at(1), p.at(0)) } else { p })
      }
    }
  }
  result.sorted(key: p => p).dedup()
}

#let find-common-placed-pairs(pairs) = {
  let result = ()
  for i in range(pairs.len()) {
    for j in range(i + 1, pairs.len()) {
      let (a0, b0) = pairs.at(i)
      let (a1, b1) = pairs.at(j)
      let common = (
        if a0 == a1 { (b0, b1) } else { none },
        if b0 == b1 { (a0, a1) } else { none },
      ).filter(x => x != none)
      if common.len() > 0 {
        let p = common.first()
        result.push(if p.at(0) > p.at(1) { (p.at(1), p.at(0)) } else { p })
      }
    }
  }
  result.sorted(key: p => p).dedup()
}

#let find-common-deltas(rules) = {
  let result = ()
  for i in range(rules.len()) {
    for j in range(i + 1, rules.len()) {
      let (x0, y0) = rules.at(i).arg
      let (x1, y1) = rules.at(j).arg
      if x0 == x1 and y0 == y1 {
        let p = (rules.at(i).deps.at(0), rules.at(j).deps.at(0))
        result.push(if p.at(0) > p.at(1) { (p.at(1), p.at(0)) } else { p })
      }
    }
  }
  result.sorted(key: p => p).dedup()
}

#let parse-extended-rules(input) = {
  let rules = (:)
  let add-rule(rules, target, rule) = {
    let ruleset = rules.at(target, default: none)
    if ruleset == none { ruleset = (rule,) } else { ruleset.push(rule) }
    rules.insert(target, ruleset)
    rules
  }
  for row in lines(input) {
    let (target, rule) = parse-rule(row)
    rules = add-rule(rules, target, rule)
    if rule.op == "add" {
      let (x, y) = rule.arg
      rules = add-rule(rules, rule.deps.at(0), make-rule("addb", (target,), arg: (-x, -y)))
    } else if rule.op == "mid" {
      rules = add-rule(rules, rule.deps.at(0), make-rule("ext", (target, rule.deps.at(1))))
      rules = add-rule(rules, rule.deps.at(1), make-rule("ext", (target, rule.deps.at(0))))
    }
  }
  let aliases = ()
  for (item, ruleset) in rules.pairs() {
    let mids = ruleset.filter(r => r.op == "mid").map(r => r.deps)
    aliases = (aliases + find-common-pairs(mids)).dedup()
    let exts = ruleset.filter(r => r.op == "ext").map(r => r.deps)
    aliases = (aliases + find-common-placed-pairs(exts)).dedup()
    let adds = ruleset.filter(r => r.op == "add" or r.op == "addb")
    aliases = (aliases + find-common-deltas(adds)).dedup()
  }
  for (a1, a2) in aliases {
    rules = add-rule(rules, a1, make-rule("alias", (a2,)))
    rules = add-rule(rules, a2, make-rule("alias", (a1,)))
  }
  for (item, ruleset) in rules.pairs() {
    for mid in ruleset.filter(r => r.op == "mid") {
      let r1 = rules.at(mid.deps.at(0))
      let r2 = rules.at(mid.deps.at(1))
      for p1 in r1.filter(r => is-add-rule(r.op)) {
        for p2 in r2.filter(r => is-add-rule(r.op)) {
          if p1.arg == p2.arg {
            let pi1 = p1.deps.first() // BGH
            let pi2 = p2.deps.first() // HMVKGB
            let ri1 = rules.at(pi1).filter(r => r.op == "ext" and r.deps.at(1) == pi2)
            let ri2 = rules.at(pi2).filter(r => r.op == "ext" and r.deps.at(1) == pi1)
            if ri1.len() == 1 and ri2.len() == 1 {
              let pc1 = ri1.first().deps.first()
              let pc2 = ri2.first().deps.first()
              if pc1 == pc2 {
                rules = add-rule(rules, item, make-rule("addm", (pc1,), arg: p1.arg))
              }
            }
          }
        }
      }
    }
  }
  rules
}

#let make-eval-report(step: none, result: none) = (
  step: step,
  result: result,
)

#let short-debug-eval-report = make-eval-report(
  step: (values, rules, counters) => (rules: rules.len(), values: values.len()),
  result: (values, rules, counters) => (counters),
)

#let full-debug-eval-report = make-eval-report(
  step: (values, rules, counters) => (rules: rules.len(), values: values.len()),
  result: (values, rules, counters) => (counters, values),
)

#let eval-all(input, report: none) = {
  let rules = parse-extended-rules(input)
  let values = (:)
  let history = ()
  let counters = (:)
  let previous-rules-len = rules.len() + 1
  while rules.len() < previous-rules-len {
    previous-rules-len = rules.len()
    let done = ()
    for (item, ruleset) in rules.pairs() {
      let (computed, op, new-values) = eval-single(values, item, ruleset)
      if computed {
        let count = counters.at(op, default: 0)
        counters.insert(op, count + 1)
        values = new-values
        done.push(item)
      }
    }
    for item in done {
      rules.remove(item)
    }
    if report != none and report.step != none {
      history.push((report.step)(values, rules, counters))
    }
  }
  if report != none {
    if report.result != none {
      history.push((report.result)(values, rules, counters))
    }
    return history
  } else {
    return values
  }
}

#let part2(input) = eval-all(input).at("X")

