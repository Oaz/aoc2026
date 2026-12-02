#let waypoints = "roygbv"
#let waypoints2 = waypoints+waypoints

#let next-total-distance(start, color) = {
  let next-waypoints = waypoints2.slice(calc.rem(start,6)+1)
  let distance = next-waypoints.position(color)
  start+distance+1
} 

#let total-distance(program) = program.clusters().fold(
  0,
  (distance,color) => next-total-distance(distance, color)
  )

#let weights = {
  waypoints2
    .slice(1,1+waypoints.len()).clusters().rev()
    .enumerate().map(x => x.rev()).to-dict()
}

#let best-program(program) = {
  program.clusters()
    .sorted(key: color => weights.at(color)).join()
}

#let max-distance(program) = total-distance(best-program(program))
