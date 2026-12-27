// The existing application retry helpers preserve raw JS rejections.
@module("#/lib/async/retry")
external networkRetry: (float, unit => promise<'data>) => promise<'data> = "networkRetry"

@module("#/lib/async/retry")
external isRetryableRequestError: JsPromise.reason => bool = "isRetryableRequestError"

@module("#/lib/async/retry")
external retry: (float, JsPromise.reason => bool, unit => promise<'data>, float) => promise<'data> =
  "retry"
