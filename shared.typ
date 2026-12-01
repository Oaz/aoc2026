// ─── shared.typ ───────────────────────────────────────────────────────────────
// Shared library for all Advent of Code 2026 days.
// Import from a day folder: #import "../shared.typ": *

// ── Parsing ──────────────────────────────────────────────────────────────────

/// Extract all integers from text (signed: a "-" counts as a negative sign,
/// unless it already follows a digit — ranges like "5-10" stay 5, 10).
#let ints(text) = {
  let out = ()
  let rest = text
  let re = regex("[0-9]+")
  while rest != "" {
    let p = rest.position(re)
    if p == none { break }
    // End of the number
    let end = p
    while end < rest.len() and rest.slice(end, end + 1).position(regex("[0-9]")) != none { end += 1 }
    // Sign: "-" right before, itself preceded by anything but a digit
    let neg = false
    if p > 0 and rest.slice(p - 1, p) == "-" {
      let prev = if p > 1 { rest.slice(p - 2, p - 1) } else { "" }
      if prev.position(regex("[0-9.]")) == none { neg = true }
    }
    let num = rest.slice(p, end)
    out.push(if neg { -int(num) } else { int(num) })
    // Consume the number by replacing it with dots ("was a digit" marker,
    // so "5-10" does not become 5, -10)
    rest = rest.slice(0, p) + ("." * (end - p)) + rest.slice(end)
  }
  out
}

// ── Report rendering ──────────────────────────────────────────────────────────

/// Day report header.
#let day-title(day, title: "") = {
  set align(center)
  text(size: 14pt, weight: "bold")[Advent of Code 2026]
  v(0.3em)
  text(size: 22pt, weight: "bold")[Day #day]
  if title != "" { v(0.3em); text(size: 13pt, style: "italic")[#title] }
  v(1em)
}

/// Highlight a result, with the expected value if provided.
#let answer(value, expected: none) = {
  let ok = expected != none and value == expected
  box(stroke: 0.7pt + gray, radius: 3pt, inset: 6pt)[
    #text(size: 13pt, weight: "bold")[Answer: #h(0.3em) #value]
    #if expected != none {
      h(0.8em)
      if ok { text(fill: rgb("#2a7a2a"))[✓ expected: #expected] }
      else { text(fill: red)[✗ expected: #expected] }
    }
  ]
}

/// Example data block, rendered in monospace.
#let example-data(data) = block(
  fill: luma(245), stroke: (left: 2pt + gray.darken(30%)),
  inset: 8pt, radius: 2pt, width: 100%,
  raw(data, lang: "text", block: true),
)

/// Full report wrapper: all document styles live here so that report.typ stays
/// minimal. Use as `#show: aoc-report.with(day: "01")` then just write headings.
#let aoc-report(day: "", title: "", body) = {
  set document(title: "AoC 2026 — Day " + day, author: "AoC 2026")
  set page(margin: (x: 2.2cm, y: 2.4cm))
  show heading.where(level: 1): it => text(size: 15pt, fill: rgb("#8b0000"), it)
  show heading.where(level: 2): it => text(size: 12pt, fill: gray.darken(40%), it)
  day-title(day, title: title)
  body
}
