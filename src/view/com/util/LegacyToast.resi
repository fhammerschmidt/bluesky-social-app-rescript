type kind = [
  | ToastTypes.kind
  | #xmark
  | #"exclamation-circle"
  | #check
  | #"clipboard-check"
  | #"circle-exclamation"
]

let convertLegacyToastType: kind => ToastTypes.kind
let show: (string, option<kind>) => unit
