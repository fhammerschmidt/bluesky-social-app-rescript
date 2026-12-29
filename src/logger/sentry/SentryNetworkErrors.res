// Pipethrough can rewrite HTTP status without rewriting the error lexicon code.
let transientStatuses = Set.fromArray([502, 503, 504])

let transientMessages = [
  /\bupstream\s?failure\b/i,
  /\bnot\s?enough\s?resources\b/i,
  /\bupstream\s?timeout\b/i,
  /operation timed out, please try again/i,
  /\bupstream server responded with a 50[234] error\b/i,
]

let isExpectedSentryNetworkError = value => {
  if NetworkError.isNetworkError(value) {
    true
  } else {
    switch RescriptAtproto.XrpcError.fromRaw(value) {
    | Response(error) if transientStatuses->Set.has(RescriptAtproto.XrpcError.status(error)) => true
    | _ =>
      switch NetworkError.safeStringify(value) {
      | Some(message) => transientMessages->Array.some(pattern => RegExp.test(pattern, message))
      | None => false
      }
    }
  }
}

type exceptionValue = {@as("type") kind: Nullable.t<string>, value: Nullable.t<string>}
type event = {@as("exception") errors: Nullable.t<{values: Nullable.t<array<exceptionValue>>}>}
type hint = {originalException?: unknown}

// Message events skip filtering: the only producers are the already-filtered
// logger and user reports, which must never be dropped.
let dropExpectedNetworkErrors = (event: event, hint: hint) =>
  switch event.errors
  ->Nullable.toOption
  ->Option.flatMap(errors => errors.values->Nullable.toOption) {
  | Some(exceptions) if Array.length(exceptions) !== 0 =>
    let candidates = [JsValue.toUnknown(hint.originalException)]
    for item of Array.asIterable(exceptions) {
      candidates->Array.push(JsValue.toUnknown(item.value))->ignore
      switch (item.kind, item.value) {
      | (Nullable.Value(kind), Nullable.Value(value)) if kind !== "" && value !== "" =>
        candidates->Array.push(JsValue.toUnknown(`${kind}: ${value}`))->ignore
      | _ => ()
      }
    }
    candidates->Array.some(isExpectedSentryNetworkError) ? Null.null : Null.make(event)
  | _ => Null.make(event)
  }
