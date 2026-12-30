type t = {
  mutable maxBatchSize: int,
  start: unit => unit,
  track: 'payload 'metadata. (string, 'payload, option<'metadata>) => unit,
  flush: unit => unit,
}

let make: unit => t
let \"MetricsClient": unit => t
