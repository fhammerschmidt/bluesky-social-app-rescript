type t = Ready | Pending | Success | Failed(option<string>)

let clearError = progress =>
  switch progress {
  | Failed(_) => Failed(None)
  | _ => progress
  }

let errorMessage = progress =>
  switch progress {
  | Failed(Some(error)) if JsValue.isTruthy(error) => Some(error)
  | _ => None
  }
