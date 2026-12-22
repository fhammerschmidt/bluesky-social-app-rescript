// Longest supported setTimeout delay (about 24.8 days).
let maxTimeout = 2147483647.0
@val @scope("Reflect") external hasField: (PollState.pollEnd, string) => bool = "has"

let useHasPollEndPassed = end => {
  let endsAt = switch end {
  | Nullable.Value(end) if Bindings.JsValue.isTruthy(end) && hasField(end, "endsAt") => end.endsAt
  | _ => None
  }
  let (now, setNow) = React.useState(() => Date.now())
  let refresh = () => {
    // Capture the same wall clock at the call site, not when React executes
    // its functional updater (which can run twice in Strict Mode).
    let current = Date.now()
    setNow(_ => current)
  }
  React.useEffect(() => {
    switch endsAt {
    | Some(endsAt) if Bindings.JsValue.isTruthy(endsAt) =>
      let delay = endsAt->Date.fromString->Date.getTime -. Date.now()
      if delay <= 0.0 {
        refresh()
        None
      } else if delay > maxTimeout {
        None
      } else {
        let timeout = Bindings.Timer.setTimeout(refresh, delay +. 1.0)
        Some(() => Bindings.Timer.clearTimeout(timeout))
      }
    | _ => None
    }
  }, [endsAt])
  switch endsAt {
  | Some(endsAt) => PollState.hasPollEndPassed({endsAt: endsAt}, Some(now))
  | None => false
  }
}
