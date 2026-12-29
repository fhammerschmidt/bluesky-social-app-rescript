// Host-neutral Sentry scope bindings; the app chooses its platform SDK.
type t
type client
type options = {enabled?: bool}
@send external getOptions: client => options = "getOptions"
@send external setFingerprint: (t, array<string>) => unit = "setFingerprint"
@send external setTags: (t, dict<string>) => unit = "setTags"
@send external setExtras: (t, 'extras) => unit = "setExtras"
@send external captureMessage: (t, string, [#warning | #error | #info]) => unit = "captureMessage"

type event = {
  event_id: option<string>,
  timestamp: option<float>,
  platform: option<string>,
  level: option<string>,
  message: option<string>,
  fingerprint: option<array<string>>,
  release: option<string>,
  dist: option<string>,
  environment: option<string>,
  tags: Nullable.t<dict<unknown>>,
  extra: Nullable.t<dict<unknown>>,
}

@send external addEventProcessor: (t, event => 'projected) => unit = "addEventProcessor"

type severity = [#debug | #info | #log | #warning | #error]

type breadcrumb = {
  category: option<string>,
  message: string,
  data: dict<unknown>,
  @as("type") kind: string,
  level: severity,
  timestamp: float,
}

type captureContext = {
  tags: dict<unknown>,
  extra: dict<unknown>,
  level?: severity,
  fingerprint?: array<string>,
}

type attachment = {filename: string, data: string, contentType: string}
@send external addAttachment: (t, attachment) => unit = "addAttachment"

type integration
type featureFlagsIntegration = private integration
@get external integrationName: integration => string = "name"
@send external addFeatureFlag: (featureFlagsIntegration, string, bool) => unit = "addFeatureFlag"
type span
type spanOptions<'attributes> = {name: string, op: string, attributes?: 'attributes}
type user = {id: string}

// These names model the actual SDK function *values*, not calls. The SDK's
// void-returning APIs are widened to unknown at this first-class boundary.
type addBreadcrumbFn = breadcrumb => unknown
type captureExceptionFn = (unknown, captureContext) => string
type captureMessageFn = (string, captureContext) => string
type captureFeedbackFn<'feedback, 'options> = ('feedback, 'options) => string
type featureFlagsIntegrationFn = unit => featureFlagsIntegration
type getClientFn = unit => option<client>
type setUserFn = user => unknown
type startInactiveSpanFn<'attributes> = spanOptions<'attributes> => span
type withActiveSpanFn<'a> = (span, unit => 'a) => 'a
type withScopeFn<'a> = (t => 'a) => 'a
type wrapFn<'props> = React.component<'props> => React.component<'props>

type sdk = {
  addBreadcrumb: addBreadcrumbFn,
  captureException: captureExceptionFn,
  captureFeedback: 'feedback 'options. captureFeedbackFn<'feedback, 'options>,
  captureMessage: captureMessageFn,
  featureFlagsIntegration: featureFlagsIntegrationFn,
  getClient: getClientFn,
  setUser: setUserFn,
  startInactiveSpan: 'attributes. startInactiveSpanFn<'attributes>,
  withActiveSpan: 'a. withActiveSpanFn<'a>,
  withScope: 'a. withScopeFn<'a>,
  wrap: 'props. wrapFn<'props>,
}

type exceptionValue = {@as("type") kind: Nullable.t<string>, value: Nullable.t<string>}
type errorEvent = {@as("exception") errors: Nullable.t<{values: Nullable.t<array<exceptionValue>>}>}
type hint = {originalException?: unknown}

@unboxed
type integrations = Native(array<integration>) | Browser(array<integration> => array<integration>)

type initOptions = {
  enabled: bool,
  dsn: option<string>,
  sendDefaultPii: bool,
  debug: bool,
  environment: string,
  dist: string,
  release: string,
  beforeSend: (errorEvent, hint) => Null.t<errorEvent>,
  ignoreErrors: array<string>,
  attachStacktrace: bool,
  sampleRate: float,
  tracesSampleRate: float,
  enableAutoSessionTracking?: bool,
  enableTombstone?: bool,
  integrations?: integrations,
  profilesSampleRate?: float,
}

@send external setBoolTag: (t, string, bool) => unit = "setTag"

@send external endSpan: span => unit = "end"
@send external setSpanAttribute: (span, string, 'value) => unit = "setAttribute"
@get @return(nullable) external enabledOption: options => option<bool> = "enabled"
