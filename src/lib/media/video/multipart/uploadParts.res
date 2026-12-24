module Types = MultipartWorkerTypes
module Abort = Bindings.Abort
module Api = MultipartApiTypes

let uploadPartWithRetry = Types.createRetry((args: Types.retryArgs) => {
  let part = args.part
  let chunk = args.chunk
  let uploadPart = args.uploadPart
  let maxAttempts = args.maxAttempts
  let signal = args.signal
  let onProgress = args.onProgress
  let checkAborted = () => {
    if Abort.aborted(signal) {
      JsExn.throw(Api.abortError())
    }
  }
  {
    maxAttempts,
    beforeAttempt: checkAborted,
    attempt: () => uploadPart({part, chunk, onProgress, signal}),
    failed: (error, attempt) => {
      checkAborted()
      if !MultipartUtils.isRetryableMultipartError(error) {
        {retry: false, wait: None}
      } else if attempt < maxAttempts {
        onProgress(0.)
        {
          retry: true,
          wait: Some(MultipartUtils.delay(MultipartUtils.retryDelayMs(attempt), signal)),
        }
      } else {
        {retry: true, wait: None}
      }
    },
  }
})

let uploadParts = async (options: Types.options) => {
  let parts = options.parts
  let reader = options.reader
  let uploadPart = options.uploadPart
  let totalBytes = options.totalBytes
  let setProgress = options.setProgress
  let signal = options.signal
  let concurrency =
    options.concurrency->Option.getOr(Int.toFloat(Constants.\"MULTIPART_CONCURRENCY"))
  let maxAttempts =
    options.maxAttempts->Option.getOr(Int.toFloat(Constants.\"MULTIPART_MAX_ATTEMPTS"))
  let reportPartProgress = AggregateProgress.createProgressAggregator(totalBytes, setProgress)
  let results = Bindings.JsArray.newSparse(Array.length(parts))
  let workerController = Abort.make()
  let abortWorkers = () => Abort.abort(workerController)
  Abort.addEventListener(signal, "abort", abortWorkers, {once: true})
  let workerSignal = Abort.signal(workerController)
  let nextIndex = ref(0)
  let worker = async () => {
    let done = ref(false)
    while !done.contents {
      if Abort.aborted(workerSignal) {
        JsExn.throw(Api.abortError())
      }
      let index = nextIndex.contents
      nextIndex := index + 1
      if index >= Array.length(parts) {
        done := true
      } else {
        let part = Array.getUnsafe(parts, index)
        let chunk = await reader.read(part.offset, part.size)
        let result = await uploadPartWithRetry({
          part,
          chunk,
          uploadPart,
          maxAttempts,
          signal: workerSignal,
          onProgress: bytesSent => reportPartProgress(part.partNumber, bytesSent),
        })
        Array.setUnsafe(results, index, result)
      }
    }
  }
  let workers = Bindings.JsArray.fromLengthWith(
    {length: Math.min(concurrency, Int.toFloat(Array.length(parts)))},
    worker,
  )
  let settled: array<
    Bindings.JsPromise.settlement<unit>,
  > = await Bindings.JsPromise.allSettledTyped(
    workers->Array.map(worker => Types.awaitWorker(worker, abortWorkers)),
  )
  Abort.removeEventListener(signal, "abort", abortWorkers)
  let failures = settled->Array.filterMap(result =>
    switch result {
    | Bindings.JsPromise.Rejected({reason}) => Some({Types.reason: Types.workerReason(reason)})
    | _ => None
    }
  )
  if Abort.aborted(signal) {
    JsExn.throw(Api.abortError())
  }
  let failure = failures->Array.find(failure =>
    switch failure.reason {
    | MultipartUtils.AbortError(_) => false
    | _ => true
    }
  )
  switch failure {
  | Some(failure) => Bindings.NativeControl.raiseReason(failure.reason)
  | None =>
    switch failures[0] {
    | Some(failure) => Bindings.NativeControl.raiseReason(failure.reason)
    | None => results
    }
  }
}
