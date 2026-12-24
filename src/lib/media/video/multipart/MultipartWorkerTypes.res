type part = PlanParts.partPlan
type result = {partNumber: float, sizeBytes: float}
type reader = {read: (float, float) => promise<Uint8Array.t>, close: unit => unit}

type partArgs = {
  part: part,
  chunk: Uint8Array.t,
  onProgress: float => unit,
  signal: Bindings.Abort.signal,
}

type uploadPart = partArgs => promise<result>

type retryArgs = {
  part: part,
  chunk: Uint8Array.t,
  uploadPart: uploadPart,
  maxAttempts: float,
  signal: Bindings.Abort.signal,
  onProgress: float => unit,
}

type decision = {retry: bool, wait: option<promise<unit>>}

type retryPlan = {
  maxAttempts: float,
  beforeAttempt: unit => unit,
  attempt: unit => promise<result>,
  failed: (MultipartUtils.reason, float) => decision,
}

@module("./multipartWorkerNative")
external createRetry: (retryArgs => retryPlan) => retryArgs => promise<result> = "createPartRetry"

@module("./multipartWorkerNative")
external awaitWorker: (promise<unit>, unit => unit) => promise<unit> = "awaitWorker"

@module("./multipartWorkerNative")
external createUploadAttempt: (
  string,
  option<bool> => promise<string>,
  (string, string, partArgs) => promise<result>,
  MultipartUtils.reason => bool,
  partArgs => unit,
) => uploadPart = "createUploadAttempt"

type options = {
  parts: array<part>,
  reader: reader,
  uploadPart: uploadPart,
  totalBytes: float,
  setProgress: float => unit,
  signal: Bindings.Abort.signal,
  concurrency: option<float>,
  maxAttempts: option<float>,
}

type failure = {reason: MultipartUtils.reason}
@get external partNumber: unknown => Nullable.t<float> = "partNumber"
@get external sizeBytes: unknown => Nullable.t<float> = "sizeBytes"
@get external message: unknown => Nullable.t<string> = "message"
@get external code: unknown => Nullable.t<string> = "error"

// Both unions cover every native JS value. Refine class discrimination
// without inspecting or changing the raw rejection representation.
external workerReason: Bindings.JsPromise.reason => MultipartUtils.reason = "%identity"
