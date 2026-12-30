let common: SentryScope.initOptions = {
  enabled: !AppEnv.isDev && JsValue.isTruthy(AppEnv.sentryDsn),
  dsn: AppEnv.sentryDsn,
  sendDefaultPii: true,
  debug: false,
  environment: AppEnv.environment,
  dist: AppEnv.bundleIdentifier,
  release: AppEnv.sentryRelease,
  beforeSend: SentryNetworkErrors.dropExpectedNetworkErrors,
  ignoreErrors: ["t is not defined", "Can't find variable: t"],
  // Automatic stacks on messages fragment Sentry issue grouping.
  attachStacktrace: false,
  sampleRate: AppEnv.isInternal ? 1.0 : 0.1,
  tracesSampleRate: AppEnv.isInternal ? 1.0 : 0.01,
}
