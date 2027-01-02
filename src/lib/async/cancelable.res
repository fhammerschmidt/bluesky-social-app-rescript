@module("./AbortError") @instanceOf("AbortError") type abortError = private JsError.t

@module("./AbortError")
external \"AbortError": JsObject.constructor<unit, abortError> = "AbortError"

@module("./AbortError") @new external abortError: unit => abortError = "AbortError"

let cancelable = (run, signal) =>
  args =>
    JsPromise.makeRaw((resolve, reject) => {
      Abort.addEventListenerDefault(signal, "abort", () =>
        reject(JsPromise.Error(abortError() :> JsError.t))
      )
      run(args)->JsPromise.thenWithRejection(resolve, reject)->ignore
    })
