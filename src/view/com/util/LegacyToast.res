// Deprecated callers still use historical icon names. Keep the compatibility
// mapping until those callers have intentionally switched to the new API.
type kind = [
  | ToastTypes.kind
  | #xmark
  | #"exclamation-circle"
  | #check
  | #"clipboard-check"
  | #"circle-exclamation"
]

let convertLegacyToastType = (kind: kind): ToastTypes.kind =>
  switch (kind :> string) {
  | "success" | "check" | "clipboard-check" => #success
  | "error" | "xmark" => #error
  | "warning" | "exclamation-circle" | "circle-exclamation" => #warning
  | "info" => #info
  | _ => #default
  }

let show = (message, kind) =>
  Toast.showText(message, {kind: convertLegacyToastType(kind->Option.getOr(#default))})
