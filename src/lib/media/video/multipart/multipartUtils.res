module Api = MultipartApiTypes
@instanceOf("TypeError") type typeError = private JsError.t

@unboxed
type reason =
  | TypeError(typeError)
  | MultipartError(Api.multipartError)
  | AbortError(Api.abortError)
  | Object(dict<unknown>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

@module("#/lib/strings/errors")
external isRetryableHttpStatus: float => bool = "isRetryableHttpStatus"

let isRetryableMultipartError = error =>
  switch error {
  | TypeError(_) => true
  | MultipartError(error) =>
    Api.errorCode(error) === Some("ServiceOverloaded") ||
    Option.isNone(Api.errorStatus(error)) ||
    isRetryableHttpStatus(Api.errorStatusValue(error))
  | _ => false
  }

let delay = (ms, signal) =>
  Promise.make((resolve, reject) => {
    let timer = ref(None)
    let onAbort = () => {
      timer.contents->Option.forEach(timer => Bindings.Timer.clearTimeout(timer))
      reject(Api.abortError())
    }
    timer := Some(Bindings.Timer.setTimeout(() => {
        Bindings.Abort.removeEventListener(signal, "abort", onAbort)
        resolve()
      }, ms))
    Bindings.Abort.addEventListener(signal, "abort", onAbort, {once: true})
  })

let retryDelayMs = attempt => {
  let ceiling = Math.min(500. * Math.pow(2., ~exp=attempt - 1.), 8000.)
  ceiling * (0.5 + Math.random() * 0.5)
}
