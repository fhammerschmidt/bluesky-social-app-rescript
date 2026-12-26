@tag("status")
type shareResult =
  | @as("shared") Shared({target: Nullable.t<string>})
  | @as("dismissed") Dismissed({})

let shareUrl: string => promise<option<shareResult>>
let simpleShareText: string => promise<unit>
