let \"LOCAL_DEV_SERVICE": string
let \"STAGING_SERVICE": string
let \"BSKY_SERVICE": string
let \"BSKY_SERVICE_DID": string
let \"PUBLIC_BSKY_SERVICE": string
let \"DEFAULT_SERVICE": string
let \"HELP_DESK_URL": string
let \"CHAT_SERVICE": string
let \"EMBED_SERVICE": string
let \"EMBED_SCRIPT": string
let \"BSKY_DOWNLOAD_URL": string
let \"STARTER_PACK_DEFAULT_SIZE": int
let \"STARTER_PACK_MAX_SIZE": int
let \"CARD_ASPECT_RATIO": float
let \"JOINED_THIS_WEEK": int
let \"DISCOVER_DEBUG_DIDS": dict<bool>
type feedbackArgs = {email?: string, handle?: string}
let \"FEEDBACK_FORM_URL": feedbackArgs => string
let \"MAX_DISPLAY_NAME": int
let \"MAX_DESCRIPTION": int
let \"MAX_PRONOUNS": int
let \"MAX_GRAPHEME_LENGTH": int
let \"MAX_DRAFT_GRAPHEME_LENGTH": int
let \"MAX_DM_GRAPHEME_LENGTH": int
let \"MAX_GROUP_NAME_GRAPHEME_LENGTH": int
let \"MAX_ALT_TEXT": int
let \"MAX_REPORT_REASON_GRAPHEME_LENGTH": int
let \"UNREAD_NOTIFICATION_CAP": int
@unboxed type predicate = Bool(bool) | Empty(string)
let \"IS_TEST_USER": option<string> => option<predicate>
let \"IS_PROD_SERVICE": option<string> => option<predicate>
let \"PROD_DEFAULT_FEED": string => string
let \"STAGING_DEFAULT_FEED": string => string
let \"PROD_FEEDS": array<string>
let \"STAGING_FEEDS": array<string>
type imageSize = MediaImageTypes.compressionOptions
let \"IMAGE_SIZE_CONFIG_POSTS": imageSize
let \"IMAGE_SIZE_CONFIG_2K_1MB": imageSize
let \"STAGING_LINK_META_PROXY": string
let \"PROD_LINK_META_PROXY": string
let \"LINK_META_PROXY": string => string
let \"STAGING_LINK_FAVICON_PROXY": string
let \"PROD_LINK_FAVICON_PROXY": string
let \"LINK_FAVICON_PROXY": unit => string
let \"STATUS_PAGE_URL": string
let createHitslop: float => NativeEvents.insets
let \"HITSLOP_10": NativeEvents.insets
let \"HITSLOP_20": NativeEvents.insets
let \"HITSLOP_30": NativeEvents.insets
let \"LANG_DROPDOWN_HITSLOP": NativeEvents.insets
let \"BACK_HITSLOP": NativeEvents.insets
let \"MAX_POST_LINES": int
let \"BSKY_APP_ACCOUNT_DID": string
let \"BSKY_FEED_OWNER_DIDS": array<string>
let \"TRENDING_DID": string
let \"TRENDING_HANDLE": string
let \"BSKY_FEEDGEN_DIDS": array<string>
let \"DISCOVER_FEED_URI": string
let \"VIDEO_FEED_URI": string
let \"STAGING_VIDEO_FEED_URI": string
let \"VIDEO_FEED_URIS": array<string>
type savedFeed = {@as("type") kind: [#feed | #timeline], value: string, pinned: bool}
let \"DISCOVER_SAVED_FEED": savedFeed
let \"TIMELINE_SAVED_FEED": savedFeed
let \"VIDEO_SAVED_FEED": savedFeed
let \"RECOMMENDED_SAVED_FEEDS": array<savedFeed>
let \"KNOWN_SHUTDOWN_FEEDS": array<string>
let \"GIF_SERVICE": string
let \"GIF_KLIPY_SEARCH": string => string
let \"GIF_KLIPY_FEATURED": string => string
let \"MAX_LABELERS": int
let \"VIDEO_SERVICE": string
let \"VIDEO_SERVICE_DID": string
let \"VIDEO_MAX_DURATION_MS": int
let \"VIDEO_MAX_SIZE_MB": int
let \"VIDEO_MAX_SIZE": int

type supportedMimeType = [
  | #"video/mp4"
  | #"video/mpeg"
  | #"video/webm"
  | #"video/quicktime"
  | #"image/gif"
]

let \"SUPPORTED_MIME_TYPES": array<supportedMimeType>
let \"EMOJI_REACTION_LIMIT": int

type urls = {
  website: {
    blog: {
      findFriendsAnnouncement: string,
      initialVerificationAnnouncement: string,
      searchTipsAndTricks: string,
    },
    support: {findFriendsPrivacyPolicy: string},
  },
}

let urls: urls
let \"PUBLIC_APPVIEW": string
let \"PUBLIC_APPVIEW_DID": string
let \"PUBLIC_STAGING_APPVIEW_DID": string
let \"DEV_ENV_APPVIEW": string
type proxyHeader
let \"BLUESKY_PROXY_HEADER": proxyHeader
let \"CHAT_PROXY_SERVICE": string
let \"MOD_PROXY_SERVICE": string
let isBlueskyModerationService: string => bool
let \"NOTIF_SERVICE": string
type webLinks = {tos: string, privacy: string, community: string, communityDeprecated: string}
let webLinks: webLinks
