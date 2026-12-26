type raw = dict<unknown>

type appNux = {
  id: string,
  completed: bool,
  expiresAt?: string,
  data: option<dict<unknown>>,
}

let parseAppNux: raw => option<appNux>
let serializeAppNux: appNux => raw
let parseNuxs: Nullable.t<array<raw>> => Nullable.t<array<appNux>>
