let options: SentryScope.initOptions = {
  ...SentrySetupOptions.common,
  enableAutoSessionTracking: false,
  enableTombstone: true,
  integrations: Native([FeatureFlags.featureFlagsIntegration :> SentryScope.integration]),
  // Only TestFlight samples Hermes profiles.
  profilesSampleRate: AppEnv.isTestFlight ? 1.0 : 0.0,
}

SentryNative.init(options)

SentryScope.setBoolTag(
  SentryNative.getGlobalScope(),
  "new_arch",
  !Nullable.isNullable(NativeApi.nativeFabricUIManager),
)
