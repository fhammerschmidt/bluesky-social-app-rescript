@module("#/state/events") external emitNetworkConfirmed: unit => unit = "emitNetworkConfirmed"
@module("#/state/events") external emitNetworkLost: unit => unit = "emitNetworkLost"

// Capture the original global once so later instrumentation doesn't replace it.
@inline(never)
let captureFetch = (fetch: Fetch.requestFn) => fetch

let realFetch = captureFetch(Fetch.globalFetch)

let run = NativeControl.createPreparedAwaitRecovery(
  args => args,
  _ => None,
  (_, _) => (),
  ((input, init)) => realFetch(input, init),
  (_, response) => {
    emitNetworkConfirmed()
    response
  },
  (_, reason) => {
    emitNetworkLost()
    JsExn.throw(reason)
  },
)

let networkAwareFetch: Fetch.requestFn = (input, init) => run((input, init))
