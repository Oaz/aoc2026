#import "../shared.typ": *

#let button-texts(input) = extract-matches(input, regex("\[([^\]]*)\]"))

#let parse-button(button) = {
  for (pattern, matcher) in (
    ("^[0-9]+$", m => n => n * 10 + int(m.text)),
    ("^\*([0-9]+)$", m => n => n * int(m.captures.at(0))),
    ("^\/([0-9]+)$", m => n => calc.floor(n / int(m.captures.at(0)))),
    ("^([0-9])->([0-9])$", m => n => int(str(n).replace(m.captures.at(0), m.captures.at(1)))),
    ("^oct$", m => n => int(str(n, base: 8))),
    ("^bksp$", m => n => calc.floor(n / 10)),
  ) {
    let matched = button.match(regex(pattern))
    if matched != none {
      return matcher(matched)
    }
  }
  return n => n
}

#let buttons(input) = button-texts(input).map(b => parse-button(b))

#let possible-results(input, filter) = {
  let buttons = buttons(input)
  let seen = ("0":0,)
  let frontier = (0,)
  let iteration = 0
  while frontier.len() > 0 {
    iteration += 1
    let next-frontier = ()
    for result in frontier {
      for press-button in buttons {
        let new-result = press-button(result)
        if filter(new-result, iteration) {
          let key = str(new-result)
          if key not in seen {
            seen.insert(key, new-result)
            next-frontier.push(new-result)
          }
        }
      }
    }
    frontier = next-frontier
  }
  return seen.values()
}

#let sum-of-possible-results(input, filter) = possible-results(input,filter).sum()

#let part1(input) = sum-of-possible-results(input, (result,iteration) => iteration <= 3)
#let part2(input) = sum-of-possible-results(input, (result,iteration) => result < 10000)
