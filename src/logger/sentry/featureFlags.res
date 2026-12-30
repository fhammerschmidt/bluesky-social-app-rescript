let featureFlagsIntegration = SentryRuntime.\"Sentry".featureFlagsIntegration()

let recordFeatureFlagEvaluation = (name, value: unknown) => {
  // Sentry accepts only boolean feature values, never string/object coercions.
  if typeof(value) === #boolean {
    SentryScope.addFeatureFlag(featureFlagsIntegration, name, JsValue.isTruthy(value))
  }
}
