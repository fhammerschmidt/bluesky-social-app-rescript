// Round by largest remainder so shares total 100%. Exact ties prefer the earlier
// option; preserve JS floating-point near-ties (e.g. [1, 4, 1] -> [17, 66, 17]).
@send external sortByRemainder: (array<int>, (int, int) => float) => array<int> = "sort"

let getVotePercents = (counts: array<float>) => {
  let total = counts->Array.reduce(0.0, (sum, count) => sum +. count)
  if total == 0.0 {
    counts->Array.map(_ => 0.0)
  } else {
    let exact = counts->Array.map(count => count /. total *. 100.0)
    let percents = exact->Array.map(Math.floor)
    let remaining = ref(100.0 -. percents->Array.reduce(0.0, (sum, percent) => sum +. percent))
    let byRemainder =
      counts
      ->Array.mapWithIndex((_, i) => i)
      ->sortByRemainder((a, b) =>
        exact->Array.getUnsafe(b) -.
        percents->Array.getUnsafe(b) -.
        (exact->Array.getUnsafe(a) -.
        percents->Array.getUnsafe(a))
      )
    for i of byRemainder->Array.asIterable {
      if remaining.contents <= 0.0 {
        break
      }
      percents->Array.setUnsafe(i, percents->Array.getUnsafe(i) +. 1.0)
      remaining := remaining.contents -. 1.0
    }
    percents
  }
}
