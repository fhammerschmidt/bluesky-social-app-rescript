// App platform flags use the existing Metro-resolved environment module.
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isWeb: bool = "IS_WEB"

@module("#/env") external isDev: bool = "IS_DEV"
@module("#/env") external isE2e: bool = "IS_E2E"

@module("#/env") external isAndroid: bool = "IS_ANDROID"

@module("#/env") external gcpProjectId: float = "GCP_PROJECT_ID"
@module("#/env") external appVersion: string = "APP_VERSION"
@module("#/env") external isTestFlight: bool = "IS_TESTFLIGHT"

@module("#/env") external isIpad: bool = "IS_IPAD"
@module("#/env") external isWebTouchDevice: bool = "IS_WEB_TOUCH_DEVICE"
@module("#/env") external isWebMobile: bool = "IS_WEB_MOBILE"
@module("#/env") external androidApiLevel: float = "ANDROID_API_LEVEL"

@module("#/env") external appConfigUrl: string = "APP_CONFIG_URL"

@module("#/env") external isInternal: bool = "IS_INTERNAL"
@module("#/env") external environment: string = "ENV"
@module("#/env") external bundleIdentifier: string = "BUNDLE_IDENTIFIER"
@module("#/env") external bundleDate: float = "BUNDLE_DATE"
@module("#/env") external sentryDsn: option<string> = "SENTRY_DSN"
@module("#/env") external sentryRelease: string = "SENTRY_RELEASE"

@module("#/env") external isWebMobileIos: bool = "IS_WEB_MOBILE_IOS"
