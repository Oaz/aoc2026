#import "../shared.typ": lines

#let lower-bound-instruction-number(barcode) = calc.max(
  barcode.clusters().dedup().filter(c => c != "?").len(),
  1
)

#let is-acceptable-instruction-number(barcode, number) = {
  let chunks = barcode.clusters().chunks(number)
  for k in range(number) {
    let seen = ()
    for chunk in chunks {
      let color = chunk.at(k, default: "?")
      if color != "?" { seen.push(color) }
    }
    if seen.dedup().len() > 1 { return false }
  }
  true
}

#let required-instruction-number(barcode) = {
  for n in range(lower-bound-instruction-number(barcode), barcode.len() + 1) {
    if is-acceptable-instruction-number(barcode, n) { return n }
  }
  error("No acceptable instruction number found")
}

#let part1(input) = lines(input).map(barcode => required-instruction-number(barcode)).sum()

#let part2(input) = required-instruction-number(input.replace(regex("\n"), ""))