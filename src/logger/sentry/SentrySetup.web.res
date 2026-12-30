let options: SentryScope.initOptions = {
  ...SentrySetupOptions.common,
  // Equivalent to native's disabled automatic session tracking.
  integrations: Browser(
    defaults =>
      defaults
      ->Array.filter(integration => SentryScope.integrationName(integration) !== "BrowserSession")
      ->Array.concat([FeatureFlags.featureFlagsIntegration :> SentryScope.integration]),
  ),
}

SentryBrowser.init(options)
