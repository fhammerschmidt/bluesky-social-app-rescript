// Canonical share catalog. Native build queries are generated from these values
// so app.config.js can load them before compilation or dependency installation.
type id = [
  | #messages
  | #whatsapp
  | #discord
  | #telegram
  | #signal
  | #germ
  | #email
  | #gmail
  | #facebook
  | #messenger
  | #line
  | #snapchat
  | #reddit
  | #x
  | #threads
]

type content = {url: string, title: string}
type associatedField = [#germ]

type iosConfig = {
  scheme?: string,
  associated?: associatedField,
  getShareUrl?: content => string,
  copyAndOpen?: bool,
  pasteFallback?: bool,
}

type androidConfig = {
  scheme?: string,
  packages?: array<string>,
  getShareUrl?: content => string,
  directShare?: bool,
}

type platform = {id: id, label: string, ios?: iosConfig, android?: androidConfig}

// Typed constructors keep direct share, paste, and URL modes mutually exclusive
// while retaining the legacy raw JS object's omitted optional keys.
let iosLink = (scheme, getShareUrl): iosConfig => {scheme, getShareUrl}

let iosLinkWithPasteFallback = (scheme, getShareUrl): iosConfig => {
  scheme,
  getShareUrl,
  pasteFallback: true,
}

let iosCopy = (scheme): iosConfig => {scheme, copyAndOpen: true}
let iosAssociated = (associated, getShareUrl): iosConfig => {associated, getShareUrl}
let androidLink = (packages, getShareUrl): androidConfig => {packages, getShareUrl}
let androidDirect = (packages): androidConfig => {packages, directShare: true}
let androidScheme = (scheme, getShareUrl): androidConfig => {scheme, getShareUrl}
let enc = Url.encodeURIComponent
let germUrl = ({url}: content) => `https://germdm.app/s/#url=${enc(url)}`
let mailUrl = ({url, title}: content) => `mailto:?subject=${enc(title)}&body=${enc(url)}`
let lineUrl = ({url}: content) => `https://line.me/R/share?text=${enc(url)}`
let snapchatUrl = ({url}: content) => `https://snapchat.com/scan?attachmentUrl=${enc(url)}`

let redditUrl = ({url, title}: content) =>
  `https://www.reddit.com/submit?url=${enc(url)}&title=${enc(title)}`

let threadsUrl = ({url}: content) => `https://www.threads.com/intent/post?text=${enc(url)}`

// Default display order reflects where people share posts today.
let \"SHARE_PLATFORMS": array<platform> = [
  {
    id: #messages,
    label: "Messages",
    ios: iosLink("sms", ({url}) => `sms:&body=${enc(url)}`),
    android: androidScheme("sms", ({url}) => `sms:?body=${enc(url)}`),
  },
  {
    id: #whatsapp,
    label: "WhatsApp",
    ios: iosLink("whatsapp", ({url}) => `whatsapp://send?text=${enc(url)}`),
    android: androidDirect(["com.whatsapp", "com.whatsapp.w4b"]),
  },
  {
    // No link fills in a message on iOS.
    id: #discord,
    label: "Discord",
    ios: iosCopy("discord"),
    android: androidDirect(["com.discord"]),
  },
  {
    id: #telegram,
    label: "Telegram",
    ios: iosLink("tg", ({url}) => `https://t.me/share/url?url=${enc(url)}`),
    // Direct share, since the t.me link may not open Telegram X.
    android: androidDirect(["org.telegram.messenger", "org.thunderdog.challegram"]),
  },
  {
    // No link fills in a message on iOS.
    id: #signal,
    label: "Signal",
    ios: iosCopy("sgnl"),
    android: androidDirect(["org.thoughtcrime.securesms"]),
  },
  {
    id: #germ,
    label: "Germ DM",
    ios: iosAssociated(#germ, germUrl),
    android: androidLink(["com.germnetwork.germdm"], germUrl),
  },
  {
    id: #email,
    label: "Email",
    ios: iosLink("mailto", mailUrl),
    android: androidScheme("mailto", mailUrl),
  },
  {
    id: #gmail,
    label: "Gmail",
    ios: iosLink("googlegmail", ({url, title}) =>
      `googlegmail:///co?subject=${enc(title)}&body=${enc(url)}`
    ),
    android: androidDirect(["com.google.android.gm"]),
  },
  {
    // The sharer.php link is reported to open the feed and drop the link.
    id: #facebook,
    label: "Facebook",
    ios: iosCopy("fb"),
    android: androidDirect(["com.facebook.katana"]),
  },
  {
    id: #messenger,
    label: "Messenger",
    // Undocumented by Meta, but it's what other apps' share sheets use.
    ios: iosLinkWithPasteFallback("fb-messenger", ({url}) =>
      `fb-messenger://share/?link=${enc(url)}`
    ),
    android: androidDirect(["com.facebook.orca"]),
  },
  {
    id: #line,
    label: "LINE",
    ios: iosLink("line", lineUrl),
    android: androidLink(["jp.naver.line.android"], lineUrl),
  },
  {
    id: #snapchat,
    label: "Snapchat",
    ios: iosLink("snapchat", snapchatUrl),
    android: androidLink(["com.snapchat.android"], snapchatUrl),
  },
  {
    id: #reddit,
    label: "Reddit",
    ios: iosLink("reddit", redditUrl),
    android: androidLink(["com.reddit.frontpage"], redditUrl),
  },
  {
    id: #x,
    label: "X",
    // Undocumented scheme; the x.com intent link is reported to open a login page.
    ios: iosLink("twitter", ({url}) => `twitter://post?message=${enc(url)}`),
    // twitter://post opens a blank composer on Android.
    android: androidLink(["com.twitter.android"], ({url}) =>
      `https://x.com/intent/post?text=${enc(url)}`
    ),
  },
  {
    id: #threads,
    label: "Threads",
    ios: iosLink("barcelona", threadsUrl),
    android: androidLink(["com.instagram.barcelona"], threadsUrl),
  },
]

let getSharePlatform = id =>
  switch \"SHARE_PLATFORMS"->Array.find(platform => platform.id === id) {
  | Some(platform) => platform
  | None => JsExn.throw(JsError.make(`Unknown share platform: ${(id :> string)}`))
  }

type nativeQueries = {
  iosSchemes: array<string>,
  androidPackages: array<string>,
  androidSchemes: array<string>,
}

let unique = values => values->Set.fromArray->Set.toArray

let getNativeQueries = (): nativeQueries => {
  iosSchemes: \"SHARE_PLATFORMS"
  ->Array.flatMap(platform =>
    switch platform.ios->Option.flatMap(config => config.scheme) {
    | Some(scheme) if scheme != "" => [scheme]
    | _ => []
    }
  )
  ->unique,
  androidPackages: \"SHARE_PLATFORMS"
  ->Array.flatMap(platform =>
    platform.android->Option.flatMap(config => config.packages)->Option.getOr([])
  )
  ->unique,
  androidSchemes: \"SHARE_PLATFORMS"
  ->Array.flatMap(platform =>
    switch platform.android->Option.flatMap(config => config.scheme) {
    | Some(scheme) if scheme != "" => [scheme]
    | _ => []
    }
  )
  ->unique,
}
