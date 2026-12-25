// Preserve the existing JS Error subclasses because the surrounding player
// uses instanceof and retains the original Error/cause identities.
type unsupportedConstructor
type notFoundConstructor
type fatalConstructor

@module("./VideoEmbedInnerWeb.shared")
external unsupportedConstructor: unsupportedConstructor = "HLSUnsupportedError"

@module("./VideoEmbedInnerWeb.shared")
external notFoundConstructor: notFoundConstructor = "VideoNotFoundError"

@module("./VideoEmbedInnerWeb.shared") external fatalConstructor: fatalConstructor = "HLSFatalError"

@module("./VideoEmbedInnerWeb.shared") @new
external unsupported: unit => JsError.t = "HLSUnsupportedError"

@module("./VideoEmbedInnerWeb.shared") @new
external notFound: unit => JsError.t = "VideoNotFoundError"

type hlsDiagnostic = {
  detail: string,
  @as("type") kind: string,
  sourceBufferName: option<string>,
  parent: option<string>,
  reason: option<string>,
  errorName: string,
  errorCode: option<int>,
}

type fragmentDiagnostic = {
  sn: Bindings.Hls.fragmentNumber,
  level: int,
  @as("type") kind: string,
  start: float,
  duration: float,
  cc: float,
}

type mediaDiagnostic = {
  errorCode: option<int>,
  errorMessage: option<string>,
  readyState: int,
  networkState: int,
  currentTime: float,
  paused: bool,
  ended: bool,
  seeking: bool,
}

type lifecycle = {documentVisibility: string, hlsIsCurrent: bool}

type diagnostics = {
  hlsError: hlsDiagnostic,
  fragment: option<fragmentDiagnostic>,
  media: option<mediaDiagnostic>,
  lifecycle: lifecycle,
  playlist: string,
}

type fatalOptions = {
  detail: string,
  @as("type") kind: string,
  cause: JsError.t,
  diagnostics: diagnostics,
}

@module("./VideoEmbedInnerWeb.shared") @new
external fatal: fatalOptions => JsError.t = "HLSFatalError"

@module("./VideoEmbedInnerWeb.shared") @instanceOf("VideoNotFoundError")
type notFoundError = private JsError.t

@module("./VideoEmbedInnerWeb.shared") @instanceOf("HLSUnsupportedError")
type unsupportedError = private JsError.t

@module("./VideoEmbedInnerWeb.shared") @instanceOf("HLSFatalError")
type fatalError = private JsError.t

@get external detail: fatalError => string = "detail"
@get external errorType: fatalError => string = "type"
@get external diagnostics: fatalError => diagnostics = "diagnostics"

@unboxed
type reason =
  | NotFound(notFoundError)
  | Unsupported(unsupportedError)
  | Fatal(fatalError)
  | Error(JsError.t)
  | Object(dict<unknown>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

external viewReason: unknown => reason = "%identity"

type tags = {hls_error_detail: string, hls_error_type: string}
type metadata = {tags?: tags, hls?: diagnostics}
@unboxed type fatalReason = FatalMetadata(fatalError) | OtherError(JsError.t)
external fatalReason: JsError.t => fatalReason = "%identity"

let metadata = error =>
  switch fatalReason(error) {
  | FatalMetadata(error) => {
      tags: {hls_error_detail: detail(error), hls_error_type: errorType(error)},
      hls: diagnostics(error),
    }
  | _ => {}
  }
