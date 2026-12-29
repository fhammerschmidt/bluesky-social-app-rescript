// Keep the literal process.env property accesses: Expo's Metro transform
// substitutes public variables from these exact expressions.
type packageInfo = {version: string}
@module("#/../package.json") external packageInfo: packageInfo = "default"

@val @scope(("process", "env"))
external envReleaseVersion: option<string> = "EXPO_PUBLIC_RELEASE_VERSION"

@val @scope(("process", "env")) external envName: option<string> = "EXPO_PUBLIC_ENV"
@val external dev: bool = "__DEV__"

@val @scope(("process", "env"))
external envBundleIdentifier: option<string> = "EXPO_PUBLIC_BUNDLE_IDENTIFIER"

@val @scope(("process", "env")) external envBundleDate: option<string> = "EXPO_PUBLIC_BUNDLE_DATE"
@val @scope(("process", "env")) external envLogLevel: option<string> = "EXPO_PUBLIC_LOG_LEVEL"
@val @scope(("process", "env")) external envLogDebug: option<string> = "EXPO_PUBLIC_LOG_DEBUG"

@val @scope(("process", "env"))
external envBlueskyProxyDid: option<string> = "EXPO_PUBLIC_BLUESKY_PROXY_DID"

@val @scope(("process", "env"))
external envChatProxyDid: option<string> = "EXPO_PUBLIC_CHAT_PROXY_DID"

@val @scope(("process", "env"))
external envModProxyDid: option<string> = "EXPO_PUBLIC_MOD_PROXY_DID"

@val @scope(("process", "env"))
external envMetricsApiHost: option<string> = "EXPO_PUBLIC_METRICS_API_HOST"

@val @scope(("process", "env"))
external envGrowthbookApiHost: option<string> = "EXPO_PUBLIC_GROWTHBOOK_API_HOST"

@val @scope(("process", "env"))
external envGrowthbookClientKey: option<string> = "EXPO_PUBLIC_GROWTHBOOK_CLIENT_KEY"

@val @scope(("process", "env")) external envSentryDsn: option<string> = "EXPO_PUBLIC_SENTRY_DSN"

@val @scope(("process", "env"))
external envGcpProjectId: option<string> = "EXPO_PUBLIC_GCP_PROJECT_ID"

@val @scope(("process", "env"))
external envGeolocationDevUrl: option<string> = "GEOLOCATION_DEV_URL"

@val @scope(("process", "env")) external envLiveEventsDevUrl: option<string> = "LIVE_EVENTS_DEV_URL"
@val @scope(("process", "env")) external envAppConfigDevUrl: option<string> = "APP_CONFIG_DEV_URL"

let envOr = (value, fallback) =>
  switch value {
  | Some(value) if value !== "" => value
  | _ => fallback
  }

let envNumber = value =>
  switch value {
  | Some(value) => JsValue.toNumber(value)
  | None => 0.
  }

// The semver fallback is required for Render.com deployments.
let \"RELEASE_VERSION" = envOr(envReleaseVersion, packageInfo.version)
let \"ENV" = envName
let \"IS_TESTFLIGHT" = \"ENV" === Some("testflight")
let \"IS_DEV" = dev
let \"IS_E2E" = \"ENV" === Some("e2e")
let \"IS_INTERNAL" = \"IS_DEV" || \"IS_TESTFLIGHT"
// Build ID is displayed in settings, date is only for increasing metric order.
let \"BUNDLE_IDENTIFIER" = envOr(envBundleIdentifier, "dev")
let \"BUNDLE_DATE" = envNumber(envBundleDate)
let \"LOG_LEVEL" = envOr(envLogLevel, "info")
let \"LOG_DEBUG" = envOr(envLogDebug, "")
let \"BLUESKY_PROXY_DID" = envOr(envBlueskyProxyDid, "did:web:api.bsky.app")
let \"CHAT_PROXY_DID" = envOr(envChatProxyDid, "did:web:api.bsky.chat")
let \"MOD_PROXY_DID" = envModProxyDid
let \"METRICS_API_HOST" = envOr(envMetricsApiHost, "https://events.bsky.app")
let \"GROWTHBOOK_API_HOST" = envOr(envGrowthbookApiHost, \"METRICS_API_HOST" ++ "/gb")
let \"GROWTHBOOK_CLIENT_KEY" = envOr(envGrowthbookClientKey, "sdk-7gkUkGy9wguUjyFe")
let \"SENTRY_DSN" = envSentryDsn
// Sentry compares releases by version when named package@version; matches
// native SDK release and source map uploads (CI workflows, Dockerfile,
// scripts/post-web-build.js).
let \"SENTRY_RELEASE" = "xyz.blueskyweb.app@" ++ \"RELEASE_VERSION"
let \"GCP_PROJECT_ID" = envNumber(envGcpProjectId)
let \"GEOLOCATION_DEV_URL" = envGeolocationDevUrl
let \"GEOLOCATION_PROD_URL" = "https://ip.bsky.app"

let \"GEOLOCATION_URL" = if \"IS_DEV" {
  \"GEOLOCATION_DEV_URL"->Option.getOr(\"GEOLOCATION_PROD_URL")
} else {
  \"GEOLOCATION_PROD_URL"
}

let \"LIVE_EVENTS_DEV_URL" = envLiveEventsDevUrl
let \"LIVE_EVENTS_PROD_URL" = "https://live-events.workers.bsky.app"

let \"LIVE_EVENTS_URL" = if \"IS_DEV" {
  \"LIVE_EVENTS_DEV_URL"->Option.getOr(\"LIVE_EVENTS_PROD_URL")
} else {
  \"LIVE_EVENTS_PROD_URL"
}

let \"APP_CONFIG_DEV_URL" = envAppConfigDevUrl
let \"APP_CONFIG_PROD_URL" = "https://app-config.workers.bsky.app"

let \"APP_CONFIG_URL" = if \"IS_DEV" {
  \"APP_CONFIG_DEV_URL"->Option.getOr(\"APP_CONFIG_PROD_URL")
} else {
  \"APP_CONFIG_PROD_URL"
}
