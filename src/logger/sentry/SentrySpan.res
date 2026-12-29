type t = SentryScope.span
type options<'attributes> = SentryScope.spanOptions<'attributes>

let inactive = options => SentryRuntime.\"Sentry".startInactiveSpan(options)

let withActive = (span, callback) =>
  Nullable.make(SentryRuntime.\"Sentry".withActiveSpan(span, callback))->Nullable.toOption

let end = SentryScope.endSpan
let setAttribute = SentryScope.setSpanAttribute

let inactiveOptional = options =>
  Nullable.make(SentryRuntime.\"Sentry".startInactiveSpan(options))->Nullable.toOption
