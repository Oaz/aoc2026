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

// Split text into non-empty lines.
#let lines(text) = text.split(regex("\r?\n")).filter(l => l != "")

// 2D grid: a list of rows, each a list of characters.
#let parse-grid(text) = lines(text).map(l => l.clusters())

// transform a grid by folding over each cell.
#let grid-fold(grid, seed, f) = {
  grid.enumerate().fold(seed, (acc, (r, row)) => {
    row.enumerate().fold(acc, (acc, (c, cell)) => {
      f(acc, cell, r, c)
    })
  })
}

// Search pattern in text
#let extract-matches(text, pattern) = {
  let results = text.matches(pattern)
  
  // Determine the number of capture groups: if captures is empty, there are 0 groups
  let has-groups = results.len() > 0 and results.first().captures.len() > 0
  
  if not has-groups {
    // 0 groups: take text directly
    results.map(m => m.text)
  } else if results.first().captures.len() == 1 {
    // 1 group: take the first capture group
    results.map(m => m.captures.at(0))
  } else {
    // 2 or more groups: take the entire captures array
    results.map(m => m.captures)
  }
}

// ── Graphics ──────────────────────────────────────────────────────────

#import "@preview/cetz:0.4.2"

#let colored-grid(data, palette, cell-size: 5mm) = {
  let rows = data.len()
  let cols = data.at(0).len()
  
  cetz.canvas({
    import cetz.draw: *
    
    for y in range(rows) {
      for x in range(cols) {
        rect(
          (x * cell-size, -y * cell-size),
          (x * cell-size + cell-size, -y * cell-size - cell-size),
          fill: palette.at(data.at(y).at(x)),
          stroke: none
        )
      }
    }
  })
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
#let answer(value, expected: none, title:"Answer") = {
  let ok = expected != none and value == expected
  box(stroke: 0.7pt + gray, radius: 3pt, inset: 6pt)[
    #text(size: 13pt, weight: "bold")[#title: #h(0.3em) #value]
    #if expected != none {
      h(0.8em)
      if ok { text(fill: rgb("#2a7a2a"))[✓ expected: #expected] }
      else { text(fill: red)[✗ expected: #expected] }
    }
  ]
}

#let aoc-block(body) = context {
  block(inset: (left: counter(heading).get().len() * 0.6em))[#body]
}

/// Example data block rendered in monospace.
/// - data: multi-line string of equal-length rows (a character grid)
/// - highlights: array of (row, col), 0-indexed
#let example-data-block(data, highlights: ()) = block(
  fill: luma(245),
  stroke: (left: 2pt + gray.darken(30%)),
  inset: 8pt,
  radius: 2pt,
  width: 100%,
  {
    let rows = data.split("\n")
    // Drop trailing empty line if data ends with "\n"
    let rows = if rows.last() == "" { rows.slice(0, -1) } else { rows }
    let hl = highlights.map(((r, c)) => (r: r, c: c))

    rows.enumerate().map(((r, line)) => {
      line.clusters().enumerate().map(((c, ch)) => {
        let hit = hl.any(h => h.r == r and h.c == c)
        if hit {
          text(font: "DejaVu Sans Mono", weight: "bold", fill: red, ch)
        } else {
          text(font: "DejaVu Sans Mono", ch)
        }
      }).join("")
    }).join(linebreak())
  },
)


#let example-data(data, highlights: ()) = aoc-block[
  #example-data-block(data, highlights: highlights)
]
/// Full report wrapper: all document styles live here so that report.typ stays
/// minimal. Use as `#show: aoc-report.with(day: "01")` then just write headings.
#let aoc-report(day: "", title: "", body) = {
  set document(title: "AoC 2026 — Day " + day, author: "AoC 2026")
  set page(margin: (x: 2.2cm, y: 2.4cm))
  set text(font: "New Computer Modern", size: 11pt)
  set par(justify: true, leading: 0.65em)

  // ---- Numbering: only levels 1 & 2 show a number ----
  set heading(numbering: (..n) => {
    let lvl = n.pos().len()
    if lvl == 1 { numbering("I.", ..n) }
    else if lvl == 2 { numbering("I.a", ..n) }
    else { none }                       // levels 3 & 4: no number
  })

  // ---- Heading look: indent + size/fill ramp for all 4 levels ----
  show heading: it => {
    let lvl    = it.level
    let i      = lvl - 1
    let indent = i * 0.6em                       // shift for ALL levels
    let size   = (15pt, 12pt, 11pt, 10.5pt).at(i)
    let fill   = (rgb("#8b0000"), gray.darken(40%),
                  gray.darken(25%), gray.darken(10%)).at(i)
    let wt     = if lvl <= 2 { "bold" } else { "regular" }
    let above  = (1.2em, 0.8em, 0.6em, 0.5em).at(i)
    let below  = (0.6em, 0.5em, 0.4em, 0.3em).at(i)

    let num = if it.numbering != none {
      numbering(it.numbering, ..counter(heading).at(it.location()))
    } else { "" }

    block(
      inset: (left: indent),
      above: above,
      below: below,
    )[
      #text(size: size, weight: wt, fill: fill)[
        #if num != "" [#num ]#it.body
      ]
      #if lvl == 1 [
        #line(length: 100%, stroke: 0.6pt + rgb("#8b0000").lighten(40%))
      ]
    ]
  }

  // ---- Indent body paragraphs to match the current heading depth ----
  show par: it => context {
    let depth = counter(heading).get().len()     // 0..4
    block(inset: (left: depth * 0.6em))[#it]
  }

  day-title(day, title: title)
  body
}