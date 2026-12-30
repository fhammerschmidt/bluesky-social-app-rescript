@module("@sentry/react-native")
external addBreadcrumb: SentryScope.addBreadcrumbFn = "addBreadcrumb"

@module("@sentry/react-native")
external captureException: SentryScope.captureExceptionFn = "captureException"

@module("@sentry/react-native")
external captureFeedback: SentryScope.captureFeedbackFn<'feedback, 'options> = "captureFeedback"

@module("@sentry/react-native")
external captureMessage: SentryScope.captureMessageFn = "captureMessage"

@module("@sentry/react-native")
external featureFlagsIntegration: SentryScope.featureFlagsIntegrationFn = "featureFlagsIntegration"

@module("@sentry/react-native") external getClient: SentryScope.getClientFn = "getClient"
@module("@sentry/react-native") external setUser: SentryScope.setUserFn = "setUser"

@module("@sentry/react-native")
external startInactiveSpan: SentryScope.startInactiveSpanFn<'attributes> = "startInactiveSpan"

@module("@sentry/react-native")
external withActiveSpan: SentryScope.withActiveSpanFn<'a> = "withActiveSpan"

@module("@sentry/react-native") external withScope: SentryScope.withScopeFn<'a> = "withScope"
@module("@sentry/react-native") external wrap: SentryScope.wrapFn<'props> = "wrap"

let api: SentryScope.sdk = {
  addBreadcrumb,
  captureException,
  captureFeedback,
  captureMessage,
  featureFlagsIntegration,
  getClient,
  setUser,
  startInactiveSpan,
  withActiveSpan,
  withScope,
  wrap,
}

@module("@sentry/react-native") external init: SentryScope.initOptions => unit = "init"
@module("@sentry/react-native") external getGlobalScope: unit => SentryScope.t = "getGlobalScope"
