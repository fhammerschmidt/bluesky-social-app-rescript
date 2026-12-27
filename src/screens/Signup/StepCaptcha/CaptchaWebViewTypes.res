@tag("reason")
type error =
  | @as("state-mismatch") StateMismatch({host: string})
  | @as("webview-error") WebviewError({host: string, cause: unknown})
  | @as("http-error") HttpError({host: string, statusCode: float, cause: unknown})

type props = {
  url: string,
  stateParam: string,
  state?: SignupState.state,
  onSuccess: string => unit,
  onError: error => unit,
  onSlow?: unit => unit,
  onBlockedLoad?: (string, bool) => unit,
}
