type t = [#idle | #filling | #failed]
type outcome = [#filled | #failed | #superseded]

// A successful fill stays busy until the feed catches up with the write.
// A failed or superseded request can be pressed again if the row remains.
let gapRowStatusAfterFill = (outcome: outcome): t =>
  switch outcome {
  | #filled => #filling
  | #failed => #failed
  | #superseded => #idle
  }
