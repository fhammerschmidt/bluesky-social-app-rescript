// iOS reports the selected page after its animation. Old skipped taps
// must not misclassify a later swipe.
let tapWindowMs = 2000.0
type taps = {tap: (int, option<float>) => unit, take: (int, option<float>) => bool}

let nowOr = now =>
  switch now {
  | Some(now) => now
  | None => Date.now()
  }

let createTabTaps = (): taps => {
  let tappedAt = Map.make()
  {
    tap: (page, now) => tappedAt->Map.set(page, nowOr(now))->ignore,
    take: (page, now) => {
      let now = nowOr(now)
      let at = tappedAt->Map.get(page)
      tappedAt->Map.delete(page)->ignore
      at->Option.mapOr(false, at => now - at <= tapWindowMs)
    },
  }
}
