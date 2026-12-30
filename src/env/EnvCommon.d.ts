import {type DidString} from '@atproto/syntax'
/**
 * The semver version of the app, as defined in `package.json.`
 *
 * N.B. The fallback is needed for Render.com deployments
 */
export declare const RELEASE_VERSION: string
/**
 * The env the app is running in e.g. development, testflight, production, e2e
 */
export declare const ENV: string
/**
 * Indicates whether the app is running in TestFlight
 */
export declare const IS_TESTFLIGHT: boolean
/**
 * Indicates whether the app is `__DEV__`
 */
export declare const IS_DEV: boolean
/**
 * Indicates whether the app is running in a test environment
 */
export declare const IS_E2E: boolean
/**
 * Indicates whether the app is `__DEV__` or TestFlight
 */
export declare const IS_INTERNAL: boolean
/**
 * The commit hash that the current bundle was made from. The user can
 * see the commit hash in the app's settings along with the other version info.
 * Useful for debugging/reporting.
 */
export declare const BUNDLE_IDENTIFIER: string
/**
 * This will always be in the format of YYMMDDHH, so that it always increases
 * for each build. This should only be used for analytics reporting and shouldn't
 * be used to identify a specific bundle.
 */
export declare const BUNDLE_DATE: number
/**
 * The log level for the app.
 */
export declare const LOG_LEVEL: 'debug' | 'info' | 'warn' | 'error'
/**
 * Enable debug logs for specific logger instances
 */
export declare const LOG_DEBUG: string
/**
 * The DID of the Bluesky appview to proxy to
 */
export declare const BLUESKY_PROXY_DID: DidString
/**
 * The DID of the chat service to proxy to
 */
export declare const CHAT_PROXY_DID: DidString
/**
 * The DID of the moderation service to proxy requests to.
 */
export declare const MOD_PROXY_DID: DidString | undefined
/**
 * Metrics API host
 */
export declare const METRICS_API_HOST: string
/**
 * Growthbook API host
 */
export declare const GROWTHBOOK_API_HOST: string
/**
 * Growthbook client key
 */
export declare const GROWTHBOOK_CLIENT_KEY: string
/**
 * Sentry DSN for telemetry
 */
export declare const SENTRY_DSN: string | undefined
/**
 * Sentry release name. Sentry only compares releases by version when they're
 * named `package@version` - a bare version gets ordered by when its release
 * record was created, which makes "resolved in release" regress on events
 * from older builds. The package matches the native SDK's default release
 * name. Source map uploads must use the same name, see `SENTRY_RELEASE` in
 * the CI workflows, `Dockerfile` and `scripts/post-web-build.js`.
 */
export declare const SENTRY_RELEASE: string
/**
 * GCP project ID which is required for native device attestation. On web, this
 * should be unset and evaluate to 0.
 */
export declare const GCP_PROJECT_ID: number
/**
 * URLs for the app config web worker. Can be a
 * locally running server, see `env.example` for more.
 */
export declare const GEOLOCATION_DEV_URL: string | undefined
export declare const GEOLOCATION_PROD_URL = 'https://ip.bsky.app'
export declare const GEOLOCATION_URL: string
/**
 * URLs for the live-event config web worker. Can be a
 * locally running server, see `env.example` for more.
 */
export declare const LIVE_EVENTS_DEV_URL: string | undefined
export declare const LIVE_EVENTS_PROD_URL =
  'https://live-events.workers.bsky.app'
export declare const LIVE_EVENTS_URL: string
/**
 * URLs for the app-config web worker. Can be a
 * locally running server, see `env.example` for more.
 */
export declare const APP_CONFIG_DEV_URL: string | undefined
export declare const APP_CONFIG_PROD_URL = 'https://app-config.workers.bsky.app'
export declare const APP_CONFIG_URL: string
