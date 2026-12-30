import {type Insets} from 'react-native'
import {type Service} from '@atproto/lex'

import {type app} from '#/lexicons'
export declare const LOCAL_DEV_SERVICE: string
export declare const STAGING_SERVICE = 'https://staging.bsky.dev'
export declare const BSKY_SERVICE = 'https://bsky.social'
export declare const BSKY_SERVICE_DID = 'did:web:bsky.social'
export declare const PUBLIC_BSKY_SERVICE = 'https://public.api.bsky.app'
export declare const DEFAULT_SERVICE = 'https://bsky.social'
export declare const HELP_DESK_URL = 'https://blueskyweb.zendesk.com/hc/en-us'
export declare const CHAT_SERVICE = 'https://api.bsky.chat'
export declare const EMBED_SERVICE = 'https://embed.bsky.app'
export declare const EMBED_SCRIPT = 'https://embed.bsky.app/static/embed.js'
export declare const BSKY_DOWNLOAD_URL = 'https://bsky.app/download'
export declare const STARTER_PACK_DEFAULT_SIZE = 150
export declare const STARTER_PACK_MAX_SIZE = 500
export declare const CARD_ASPECT_RATIO: number
export declare const JOINED_THIS_WEEK = 560000
export declare const DISCOVER_DEBUG_DIDS: Record<string, true>
export declare function FEEDBACK_FORM_URL({
  email,
  handle,
}: {
  email?: string
  handle?: string
}): string
export declare const MAX_DISPLAY_NAME = 64
export declare const MAX_DESCRIPTION = 256
export declare const MAX_PRONOUNS = 20
export declare const MAX_GRAPHEME_LENGTH = 300
export declare const MAX_DRAFT_GRAPHEME_LENGTH = 1000
export declare const MAX_DM_GRAPHEME_LENGTH = 1000
export declare const MAX_GROUP_NAME_GRAPHEME_LENGTH = 50
export declare const MAX_ALT_TEXT = 2000
export declare const MAX_REPORT_REASON_GRAPHEME_LENGTH = 2000
/** Moderation inbox badges display 99+ at or above this unread count. */
export declare const UNREAD_NOTIFICATION_CAP = 100
export declare function IS_TEST_USER(handle?: string): boolean | '' | undefined
export declare function IS_PROD_SERVICE(url?: string): boolean | '' | undefined
export declare const PROD_DEFAULT_FEED: (rkey: string) => string
export declare const STAGING_DEFAULT_FEED: (rkey: string) => string
export declare const PROD_FEEDS: string[]
export declare const STAGING_FEEDS: string[]
export declare const IMAGE_SIZE_CONFIG_POSTS: {
  maxDimension: number
  maxSize: number
}
export declare const IMAGE_SIZE_CONFIG_2K_1MB: {
  maxDimension: number
  maxSize: number
}
export declare const STAGING_LINK_META_PROXY =
  'https://cardyb.staging.bsky.dev/v1/extract?url='
export declare const PROD_LINK_META_PROXY =
  'https://cardyb.bsky.app/v1/extract?url='
export declare function LINK_META_PROXY(
  _serviceUrl: string,
):
  | 'https://cardyb.staging.bsky.dev/v1/extract?url='
  | 'https://cardyb.bsky.app/v1/extract?url='
export declare const STAGING_LINK_FAVICON_PROXY =
  'https://cardyb.staging.bsky.dev/v1/favicon?url='
export declare const PROD_LINK_FAVICON_PROXY =
  'https://cardyb.bsky.app/v1/favicon?url='
/** Serves a page's favicon as a PNG, at most 64px. */
export declare function LINK_FAVICON_PROXY():
  | 'https://cardyb.staging.bsky.dev/v1/favicon?url='
  | 'https://cardyb.bsky.app/v1/favicon?url='
export declare const STATUS_PAGE_URL = 'https://status.bsky.app/'
export declare const createHitslop: (size: number) => Insets
export declare const HITSLOP_10: Readonly<{
  bottom?: number | undefined
  left?: number | undefined
  right?: number | undefined
  top?: number | undefined
}>
export declare const HITSLOP_20: Readonly<{
  bottom?: number | undefined
  left?: number | undefined
  right?: number | undefined
  top?: number | undefined
}>
export declare const HITSLOP_30: Readonly<{
  bottom?: number | undefined
  left?: number | undefined
  right?: number | undefined
  top?: number | undefined
}>
export declare const LANG_DROPDOWN_HITSLOP: {
  top: number
  bottom: number
  left: number
  right: number
}
export declare const BACK_HITSLOP: Readonly<{
  bottom?: number | undefined
  left?: number | undefined
  right?: number | undefined
  top?: number | undefined
}>
export declare const MAX_POST_LINES = 25
export declare const BSKY_APP_ACCOUNT_DID = 'did:plc:z72i7hdynmk6r22z27h6tvur'
export declare const BSKY_FEED_OWNER_DIDS: string[]
export declare const TRENDING_DID = 'did:plc:qrz3lhbyuxbeilrc6nekdqme'
export declare const TRENDING_HANDLE = 'trending.bsky.app'
/**
 * Service DIDs of our own feed generators, mirroring the appview's
 * `BSKY_FEEDGEN_DIDS` (bsky-infra `appview_bsky_feedgen_dids`). The appview
 * only forwards `x-atproto-*` headers to these.
 */
export declare const BSKY_FEEDGEN_DIDS: string[]
export declare const DISCOVER_FEED_URI =
  'at://did:plc:z72i7hdynmk6r22z27h6tvur/app.bsky.feed.generator/whats-hot'
export declare const VIDEO_FEED_URI =
  'at://did:plc:z72i7hdynmk6r22z27h6tvur/app.bsky.feed.generator/thevids'
export declare const STAGING_VIDEO_FEED_URI =
  'at://did:plc:yofh3kx63drvfljkibw5zuxo/app.bsky.feed.generator/thevids'
export declare const VIDEO_FEED_URIS: string[]
export declare const DISCOVER_SAVED_FEED: {
  type: string
  value: string
  pinned: boolean
}
export declare const TIMELINE_SAVED_FEED: {
  type: string
  value: string
  pinned: boolean
}
export declare const VIDEO_SAVED_FEED: {
  type: string
  value: string
  pinned: boolean
}
export declare const RECOMMENDED_SAVED_FEEDS: Pick<
  app.bsky.actor.defs.SavedFeed,
  'type' | 'value' | 'pinned'
>[]
export declare const KNOWN_SHUTDOWN_FEEDS: string[]
export declare const GIF_SERVICE = 'https://gifs.bsky.app'
export declare const GIF_KLIPY_SEARCH: (params: string) => string
export declare const GIF_KLIPY_FEATURED: (params: string) => string
export declare const MAX_LABELERS = 20
export declare const VIDEO_SERVICE = 'https://video.bsky.app'
export declare const VIDEO_SERVICE_DID = 'did:web:video.bsky.app'
export declare const VIDEO_MAX_DURATION_MS: number
/**
 * Maximum size of a video in megabytes, _not_ mebibytes. Backend uses
 * ISO megabytes.
 */
export declare const VIDEO_MAX_SIZE_MB = 300
export declare const VIDEO_MAX_SIZE: number
export declare const SUPPORTED_MIME_TYPES: readonly [
  'video/mp4',
  'video/mpeg',
  'video/webm',
  'video/quicktime',
  'image/gif',
]
export type SupportedMimeTypes = (typeof SUPPORTED_MIME_TYPES)[number]
export declare const EMOJI_REACTION_LIMIT = 5
export declare const urls: {
  website: {
    blog: {
      findFriendsAnnouncement: string
      initialVerificationAnnouncement: string
      searchTipsAndTricks: string
    }
    support: {
      findFriendsPrivacyPolicy: string
    }
  }
}
export declare const PUBLIC_APPVIEW = 'https://api.bsky.app'
export declare const PUBLIC_APPVIEW_DID = 'did:web:api.bsky.app'
export declare const PUBLIC_STAGING_APPVIEW_DID = 'did:web:api.staging.bsky.dev'
export declare const DEV_ENV_APPVIEW: string
export declare const BLUESKY_PROXY_HEADER: {
  value: string
  get(): Service
  set(value: string): void
}
/**
 * The chat service's proxy target, in the `did#service_id` form a lex client's
 * `service` option takes. A client constructed with it emits `atproto-proxy:
 * <this value>` on every request, which is what routes `chat.bsky.*` calls to
 * the chat service.
 *
 * The DID comes from the env-configurable `CHAT_PROXY_DID` (via
 * `EXPO_PUBLIC_CHAT_PROXY_DID`) rather than a hard-coded constant, so the
 * target can be retargeted per environment.
 */
export declare const CHAT_PROXY_SERVICE: Service
/**
 * Moderation service, in the `did#service_id` form a lex client's per-call
 * `service` option takes. Passing it emits `atproto-proxy: <this value>` on that
 * one request. The DID defaults to Bluesky's labeler but can be overridden for
 * local Ozone development.
 *
 * Reports and appeals aimed at a DIFFERENT labeler build their own value from
 * that labeler's creator did instead, so this is a per-call option rather than a
 * client-level one like {@link CHAT_PROXY_SERVICE}.
 */
export declare const MOD_PROXY_SERVICE: Service
/** Bluesky's own moderation service, which may be overridden for local Ozone. */
export declare function isBlueskyModerationService(did: string): boolean
/**
 * The notification service's proxy target, in the `did#service_id` form a lex
 * client's per-call `service` option takes. Passing it emits `atproto-proxy:
 * <this value>` on that one request, which is what routes push registration to
 * the notification service (replaces the old
 * `BLUESKY_NOTIF_SERVICE_HEADERS`).
 */
export declare const NOTIF_SERVICE: Service
export declare const webLinks: {
  tos: string
  privacy: string
  community: string
  communityDeprecated: string
}
