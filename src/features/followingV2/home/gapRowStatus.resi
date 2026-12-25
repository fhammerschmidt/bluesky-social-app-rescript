type t = [#idle | #filling | #failed]
type outcome = [#filled | #failed | #superseded]
let gapRowStatusAfterFill: outcome => t
