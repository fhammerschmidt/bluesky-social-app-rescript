let networkErrorPatterns = [
  // Case-sensitive: lowercase "aborted" may describe an unrelated failure.
  /\bAbort(?:ed|Error)?\b/,
  /network request failed/i,
  /failed to fetch/i,
  /fetch failed/i,
  /\bload failed\b/i,
  /upstream service unreachable/i,
  /networkerror when attempting to fetch resource/i,
  /internet connection appears to be offline/i,
  /network connection was lost/i,
  /unknownhostexception/i,
  /unable to resolve host/i,
  /server with the specified hostname could not be found/i,
  /network request timed out/i,
  /connectexception: failed to connect/i,
  /sslhandshakeexception: connection closed/i,
]

// Native String conversion can throw for a proxy or custom toString.
let safeStringify = value =>
  try {Some(JsValue.toString(value))} catch {
  | _ => None
  }

let rec isNetworkErrorInner = (value, seen) => {
  let matches = switch safeStringify(value) {
  | Some(message) => JsArray.some(networkErrorPatterns, pattern => RegExp.test(pattern, message))
  | None => false
  }
  if matches {
    true
  } else if (
    typeof(value) != #object ||
    value === JsValue.toUnknown(Nullable.null) ||
    switch seen {
    | Some(seen) => Set.has(seen, value)
    | None => false
    }
  ) {
    false
  } else if !JsObject.hasProperty(value, "cause") {
    false
  } else {
    let nextSeen = switch seen {
    | Some(seen) => seen
    | None => Set.make()
    }
    Set.add(nextSeen, value)
    // Keep an actual recursive JS call: an endlessly fresh cause chain must
    // still exhaust the native stack and reach the caller's wildcard catch,
    // rather than being transformed into an unbounded loop.
    JsValue.isTruthy(isNetworkErrorInner(JsObject.get(value, "cause"), Some(nextSeen)))
  }
}

// Ignore unreadable causes without normalizing arbitrary thrown reasons.
let isNetworkError = value =>
  try {isNetworkErrorInner(value, None)} catch {
  | _ => false
  }
