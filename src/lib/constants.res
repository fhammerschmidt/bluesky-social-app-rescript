@module("#/env") external blueskyProxyDid: string = "BLUESKY_PROXY_DID"
@module("#/env") external chatProxyDid: string = "CHAT_PROXY_DID"
@module("#/env") external modProxyDid: option<string> = "MOD_PROXY_DID"

@val @scope(("process", "env"))
external envDevAppview: option<string> = "EXPO_PUBLIC_DEV_ENV_APPVIEW_URL"

let \"LOCAL_DEV_SERVICE" =
  NativeApi.Platform.os === "android" ? "http://10.0.2.2:2583" : "http://localhost:2583"

let \"STAGING_SERVICE" = "https://staging.bsky.dev"
let \"BSKY_SERVICE" = "https://bsky.social"
let \"BSKY_SERVICE_DID" = "did:web:bsky.social"
let \"PUBLIC_BSKY_SERVICE" = "https://public.api.bsky.app"
let \"DEFAULT_SERVICE" = \"BSKY_SERVICE"
let \"HELP_DESK_URL" = "https://blueskyweb.zendesk.com/hc/en-us"
let \"CHAT_SERVICE" = "https://api.bsky.chat"
let \"EMBED_SERVICE" = "https://embed.bsky.app"
let \"EMBED_SCRIPT" = \"EMBED_SERVICE" ++ "/static/embed.js"
let \"BSKY_DOWNLOAD_URL" = "https://bsky.app/download"
let \"STARTER_PACK_DEFAULT_SIZE" = 150
let \"STARTER_PACK_MAX_SIZE" = 500
let \"CARD_ASPECT_RATIO" = 1200. / 630.
// Estimated weekly signups until the server offers this aggregate (12/18/24).
let \"JOINED_THIS_WEEK" = 560000

let \"DISCOVER_DEBUG_DIDS" = dict{
  "did:plc:oisofpd7lj26yvgiivf3lxsi": true, // hailey.at
  "did:plc:p2cp5gopk7mgjegy6wadk3ep": true, // samuel.bsky.team
  "did:plc:ragtjsm2j2vknwkz3zp4oxrd": true, // pfrazee.com
  "did:plc:vpkhqolt662uhesyj6nxm7ys": true, // why.bsky.team
  "did:plc:3jpt2mvvsumj2r7eqk4gzzjz": true, // esb.lol
  "did:plc:vjug55kidv6sye7ykr5faxxn": true, // emilyliu.me
  "did:plc:tgqseeot47ymot4zro244fj3": true, // iwsmith.bsky.social
  "did:plc:2dzyut5lxna5ljiaasgeuffz": true, // darrin.bsky.team
}

type feedbackArgs = {email?: string, handle?: string}
let baseFeedbackFormUrl = \"HELP_DESK_URL" ++ "/requests/new"

let \"FEEDBACK_FORM_URL" = ({?email, ?handle}: feedbackArgs) =>
  switch email {
  | Some(email) if email !== "" =>
    let url =
      baseFeedbackFormUrl ++ "?tf_anonymous_requester_email=" ++ Url.encodeURIComponent(email)
    switch handle {
    | Some(handle) if handle !== "" =>
      url ++ "&tf_17205412673421=" ++ Url.encodeURIComponent(handle)
    | _ => url
    }
  | _ => baseFeedbackFormUrl
  }

let \"MAX_DISPLAY_NAME" = 64
let \"MAX_DESCRIPTION" = 256
let \"MAX_PRONOUNS" = 20
let \"MAX_GRAPHEME_LENGTH" = 300
let \"MAX_DRAFT_GRAPHEME_LENGTH" = 1000
let \"MAX_DM_GRAPHEME_LENGTH" = 1000
let \"MAX_GROUP_NAME_GRAPHEME_LENGTH" = 50
// Increased from the recommended 100 per user feedback.
let \"MAX_ALT_TEXT" = 2000
let \"MAX_REPORT_REASON_GRAPHEME_LENGTH" = 2000

/** Moderation inbox badges display 99+ at or above this unread count. */
let \"UNREAD_NOTIFICATION_CAP" = 100

// These legacy JS predicates return an empty string/undefined for absent input.
@unboxed type predicate = Bool(bool) | Empty(string)

let \"IS_TEST_USER" = handle =>
  switch handle {
  | None => None
  | Some("") => Some(Empty(""))
  | Some(handle) => Some(Bool(String.endsWith(handle, ".test")))
  }

let \"IS_PROD_SERVICE" = url =>
  switch url {
  | None => None
  | Some("") => Some(Empty(""))
  | Some(url) =>
    Some(Bool(url !== \"STAGING_SERVICE" && !String.startsWith(url, \"LOCAL_DEV_SERVICE")))
  }

let \"PROD_DEFAULT_FEED" = rkey =>
  "at://did:plc:z72i7hdynmk6r22z27h6tvur/app.bsky.feed.generator/" ++ rkey

let \"STAGING_DEFAULT_FEED" = rkey =>
  "at://did:plc:yofh3kx63drvfljkibw5zuxo/app.bsky.feed.generator/" ++ rkey

let \"PROD_FEEDS" = [
  "feedgen|" ++ \"PROD_DEFAULT_FEED"("whats-hot"),
  "feedgen|" ++ \"PROD_DEFAULT_FEED"("thevids"),
  "feedgen|" ++ \"PROD_DEFAULT_FEED"("atmosphere-activity"),
  "feedgen|" ++ \"PROD_DEFAULT_FEED"("atmosphere-articles"),
  "feedgen|" ++ \"PROD_DEFAULT_FEED"("atmosphere-publications"),
  "feedgen|" ++ \"PROD_DEFAULT_FEED"("atmosphere-galleries"),
]

let \"STAGING_FEEDS" = [
  "feedgen|" ++ \"STAGING_DEFAULT_FEED"("whats-hot"),
  "feedgen|" ++ \"STAGING_DEFAULT_FEED"("thevids"),
]

type imageSize = MediaImageTypes.compressionOptions
let \"IMAGE_SIZE_CONFIG_POSTS": imageSize = {maxDimension: 4000., maxSize: 2000000.}
let \"IMAGE_SIZE_CONFIG_2K_1MB": imageSize = {maxDimension: 2000., maxSize: 1000000.}
let \"STAGING_LINK_META_PROXY" = "https://cardyb.staging.bsky.dev/v1/extract?url="
let \"PROD_LINK_META_PROXY" = "https://cardyb.bsky.app/v1/extract?url="

let \"LINK_META_PROXY" = _serviceUrl =>
  AppEnv.isDev ? \"STAGING_LINK_META_PROXY" : \"PROD_LINK_META_PROXY"

let \"STAGING_LINK_FAVICON_PROXY" = "https://cardyb.staging.bsky.dev/v1/favicon?url="
let \"PROD_LINK_FAVICON_PROXY" = "https://cardyb.bsky.app/v1/favicon?url="

/** Serves a page's favicon as a PNG, at most 64px. */
let \"LINK_FAVICON_PROXY" = () =>
  AppEnv.isDev ? \"STAGING_LINK_FAVICON_PROXY" : \"PROD_LINK_FAVICON_PROXY"

let \"STATUS_PAGE_URL" = "https://status.bsky.app/"

let createHitslop = (size): NativeEvents.insets => {
  top: size,
  left: size,
  bottom: size,
  right: size,
}

let \"HITSLOP_10" = createHitslop(10.)
let \"HITSLOP_20" = createHitslop(20.)
let \"HITSLOP_30" = createHitslop(30.)
let \"LANG_DROPDOWN_HITSLOP": NativeEvents.insets = {top: 10., bottom: 10., left: 4., right: 4.}
let \"BACK_HITSLOP" = \"HITSLOP_30"
let \"MAX_POST_LINES" = 25
let \"BSKY_APP_ACCOUNT_DID" = "did:plc:z72i7hdynmk6r22z27h6tvur"

let \"BSKY_FEED_OWNER_DIDS" = [
  \"BSKY_APP_ACCOUNT_DID",
  "did:plc:vpkhqolt662uhesyj6nxm7ys",
  "did:plc:q6gjnaw2blty4crticxkmujt",
]

let \"TRENDING_DID" = "did:plc:qrz3lhbyuxbeilrc6nekdqme"
let \"TRENDING_HANDLE" = "trending.bsky.app"

// Own feed generators mirrored from appview; appview forwards x-atproto-*
// headers only to these service DIDs.
let \"BSKY_FEEDGEN_DIDS" = [
  "did:web:discover.bsky.app",
  "did:web:recs.bsky.app",
  "did:plc:vbhkj3ctoccyhckoktyfyrop", // staging
  \"TRENDING_DID",
  \"BSKY_APP_ACCOUNT_DID",
]

let \"DISCOVER_FEED_URI" = "at://did:plc:z72i7hdynmk6r22z27h6tvur/app.bsky.feed.generator/whats-hot"
let \"VIDEO_FEED_URI" = "at://did:plc:z72i7hdynmk6r22z27h6tvur/app.bsky.feed.generator/thevids"
let \"STAGING_VIDEO_FEED_URI" = "at://did:plc:yofh3kx63drvfljkibw5zuxo/app.bsky.feed.generator/thevids"
let \"VIDEO_FEED_URIS" = [\"VIDEO_FEED_URI", \"STAGING_VIDEO_FEED_URI"]
type savedFeed = {@as("type") kind: [#feed | #timeline], value: string, pinned: bool}
let \"DISCOVER_SAVED_FEED": savedFeed = {kind: #feed, value: \"DISCOVER_FEED_URI", pinned: true}
let \"TIMELINE_SAVED_FEED": savedFeed = {kind: #timeline, value: "following", pinned: true}
let \"VIDEO_SAVED_FEED": savedFeed = {kind: #feed, value: \"VIDEO_FEED_URI", pinned: true}
let \"RECOMMENDED_SAVED_FEEDS" = [\"DISCOVER_SAVED_FEED", \"TIMELINE_SAVED_FEED"]

let \"KNOWN_SHUTDOWN_FEEDS" = [
  "at://did:plc:wqowuobffl66jv3kpsvo7ak4/app.bsky.feed.generator/the-algorithm",
]

let \"GIF_SERVICE" = "https://gifs.bsky.app"
let \"GIF_KLIPY_SEARCH" = params => \"GIF_SERVICE" ++ "/klipy/v2/search?" ++ params
let \"GIF_KLIPY_FEATURED" = params => \"GIF_SERVICE" ++ "/klipy/v2/featured?" ++ params
let \"MAX_LABELERS" = 20
let \"VIDEO_SERVICE" = "https://video.bsky.app"
let \"VIDEO_SERVICE_DID" = "did:web:video.bsky.app"
let \"VIDEO_MAX_DURATION_MS" = 10 * 60 * 1000

/** ISO megabytes, not mebibytes. */
let \"VIDEO_MAX_SIZE_MB" = 300

let \"VIDEO_MAX_SIZE" = \"VIDEO_MAX_SIZE_MB" * 1000 * 1000

type supportedMimeType = [
  | #"video/mp4"
  | #"video/mpeg"
  | #"video/webm"
  | #"video/quicktime"
  | #"image/gif"
]

let \"SUPPORTED_MIME_TYPES": array<supportedMimeType> = [
  #"video/mp4",
  #"video/mpeg",
  #"video/webm",
  #"video/quicktime",
  #"image/gif",
]

let \"EMOJI_REACTION_LIMIT" = 5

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

let urls: urls = {
  website: {
    blog: {
      findFriendsAnnouncement: "https://bsky.social/about/blog/12-16-2025-find-friends",
      initialVerificationAnnouncement: "https://bsky.social/about/blog/04-21-2025-verification",
      searchTipsAndTricks: "https://bsky.social/about/blog/05-31-2024-search",
    },
    support: {
      findFriendsPrivacyPolicy: "https://bsky.social/about/support/find-friends-privacy-policy",
    },
  },
}

let \"PUBLIC_APPVIEW" = "https://api.bsky.app"
let \"PUBLIC_APPVIEW_DID" = "did:web:api.bsky.app"
let \"PUBLIC_STAGING_APPVIEW_DID" = "did:web:api.staging.bsky.dev"

let \"DEV_ENV_APPVIEW" = switch envDevAppview {
| Some(value) if value !== "" => value
| _ => "http://localhost:2584"
}

// Native receiver methods exist for the E2E proxy override. Keep their
// actual JavaScript this behavior without a recursive record or JS glue.
type headerReceiver = {mutable value: string}

type proxyHeader = {
  mutable value: string,
  get: Primitive_js_extern.Callback.arity1<headerReceiver => string>,
  set: Primitive_js_extern.Callback.arity2<(headerReceiver, string) => unit>,
}

let \"BLUESKY_PROXY_HEADER": proxyHeader = {
  value: blueskyProxyDid ++ "#bsky_appview",
  get: @this (self: headerReceiver) => self.value,
  set: @this (self: headerReceiver, value: string) => self.value = value,
}

// Per-service lex client proxy options retain env-configurable service DIDs.
let \"CHAT_PROXY_SERVICE" = chatProxyDid ++ "#bsky_chat"

let moderationDid = () =>
  switch modProxyDid {
  | Some(did) if did !== "" => did
  | _ => BskyModeration.did
  }

let \"MOD_PROXY_SERVICE" = moderationDid() ++ "#atproto_labeler"

/** Bluesky's own moderation service, which may be overridden for local Ozone. */
let isBlueskyModerationService = did => did === moderationDid()

let \"NOTIF_SERVICE" = blueskyProxyDid ++ "#bsky_notif"
type webLinks = {tos: string, privacy: string, community: string, communityDeprecated: string}

let webLinks: webLinks = {
  tos: "https://bsky.social/about/support/tos",
  privacy: "https://bsky.social/about/support/privacy-policy",
  community: "https://bsky.social/about/support/community-guidelines",
  communityDeprecated: "https://bsky.social/about/support/community-guidelines-deprecated",
}
