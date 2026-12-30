@module("@sentry/browser") external addBreadcrumb: SentryScope.addBreadcrumbFn = "addBreadcrumb"

@module("@sentry/browser")
external captureException: SentryScope.captureExceptionFn = "captureException"

@module("@sentry/browser")
external captureFeedback: SentryScope.captureFeedbackFn<'feedback, 'options> = "captureFeedback"

@module("@sentry/browser") external captureMessage: SentryScope.captureMessageFn = "captureMessage"

@module("@sentry/browser")
external featureFlagsIntegration: SentryScope.featureFlagsIntegrationFn = "featureFlagsIntegration"

@module("@sentry/browser") external getClient: SentryScope.getClientFn = "getClient"
@module("@sentry/browser") external setUser: SentryScope.setUserFn = "setUser"

@module("@sentry/browser")
external startInactiveSpan: SentryScope.startInactiveSpanFn<'attributes> = "startInactiveSpan"

@module("@sentry/browser")
external withActiveSpan: SentryScope.withActiveSpanFn<'a> = "withActiveSpan"

@module("@sentry/browser") external withScope: SentryScope.withScopeFn<'a> = "withScope"
let wrap = component => component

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

@module("@sentry/browser") external init: SentryScope.initOptions => unit = "init"
