@module("tlds") external tlds: array<string> = "default"
@module("#/lib/constants") external bskyService: string = "BSKY_SERVICE"
@module("#/lib/strings/handles") external isInvalidHandle: string => bool = "isInvalidHandle"
@val external isDev: bool = "__DEV__"

type logger
type logDetails = {safeMessage: unknown}
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, logDetails) => unit = "error"

let bskyAppHost = "https://bsky.app"
let bskyHostingEndswith = ".host.bsky.network"

let bskyTrustedHosts = Array.concat(
  ["bsky\\.app", "bsky\\.social", "blueskyweb\\.xyz", "blueskyweb\\.zendesk\\.com"],
  if isDev {
    ["localhost:19006", "localhost:8100"]
  } else {
    []
  },
)

/*
 * Preserve the existing trust policy verbatim: any trusted host by itself or
 * with a subdomain, relative paths and #. This port does not revise the policy.
 */
let trustedRegex = RegExp.fromString(
  "^(http(s)?://(([\\w-]+\\.)?" ++ bskyTrustedHosts->Array.join("|([\\w-]+\\.)?") ++ ")|/|#)",
)

let canParseUrl = (url, base) =>
  try {
    UrlBindings.makeInputWithBase(url, base)->ignore
    true
  } catch {
  | _ => false
  }

let isValidDomain = str =>
  switch tlds->Array.find(tld => {
    let i = str->String.lastIndexOf(tld)
    i != -1 && str->String.charAt(i - 1) == "." && i == str->String.length - tld->String.length
  }) {
  | Some(tld) => tld != ""
  | None => false
  }

let makeRecordUri = (didOrName, collection, rkey) => {
  let urip = UrlBindings.atUri("at://placeholder.placeholder/")
  urip->UrlBindings.setAtUriHost(didOrName)
  urip->UrlBindings.setCollection(collection)
  urip->UrlBindings.setRkey(rkey)
  urip->UrlBindings.atUriToString
}

let toNiceDomain = url =>
  try {
    let urlp = UrlBindings.make(url)
    let host = urlp->UrlBindings.host
    if `https://${host}` == bskyService {
      "Bluesky Social"
    } else if host != "" {
      host
    } else {
      url
    }
  } catch {
  | _ => url
  }

let toShortUrl = url =>
  try {
    let urlp = UrlBindings.make(url)
    let protocol = urlp->UrlBindings.protocol
    if protocol != "http:" && protocol != "https:" {
      url
    } else {
      let pathname = urlp->UrlBindings.pathname
      let path =
        if pathname == "/" {
          ""
        } else {
          pathname
        } ++
        urlp->UrlBindings.search ++
        urlp->UrlBindings.hash
      if path->String.length > 15 {
        urlp->UrlBindings.host ++ path->String.slice(~start=0, ~end=13) ++ "..."
      } else {
        urlp->UrlBindings.host ++ path
      }
    }
  } catch {
  | _ => url
  }

let toShareUrl = url =>
  if !(url->String.startsWith("https")) {
    let urlp = UrlBindings.make("https://bsky.app")
    urlp->UrlBindings.setPathname(url)
    urlp->UrlBindings.urlToString
  } else {
    url
  }

let toBskyAppUrl = url => UrlBindings.makeWithBase(url, bskyAppHost)->UrlBindings.urlToString

let toNiceHostingUrl = url =>
  try {
    let urlp = UrlBindings.make(url)
    let host = urlp->UrlBindings.host
    if host->String.endsWith(bskyHostingEndswith) {
      "Bluesky"
    } else {
      host
    }
  } catch {
  | _ => url
  }

/** True for the Bluesky-operated PDS host or hosted PDS subdomains. */
let isBlueskyHostedUrl = url =>
  try {
    let host = UrlBindings.make(url)->UrlBindings.host
    host == UrlBindings.make(bskyService)->UrlBindings.host ||
      host->String.endsWith(bskyHostingEndswith)
  } catch {
  | _ => false
  }

let isBskyAppUrl = url => url->String.startsWith("https://bsky.app/")
let isRelativeUrl = url => /^\/[^/]/->RegExp.test(url)
let isBskyRSSUrl = url => (isBskyAppUrl(url) || isRelativeUrl(url)) && /\/rss\/?$/->RegExp.test(url)

let isExternalUrl = url => {
  let externalUrl = !isBskyAppUrl(url) && url->String.startsWith("http")
  let rss = isBskyRSSUrl(url)
  externalUrl || rss
}

let isTrustedUrl = url => trustedRegex->RegExp.test(url)

let isBskyPostUrl = url =>
  if isBskyAppUrl(url) {
    try {
      /profile\/(?<name>[^/]+)\/post\/(?<rkey>[^/]+)/i->RegExp.test(
        UrlBindings.make(url)->UrlBindings.pathname,
      )
    } catch {
    | _ => false
    }
  } else {
    false
  }

let isBskyCustomFeedUrl = url =>
  if isBskyAppUrl(url) {
    try {
      /profile\/(?<name>[^/]+)\/feed\/(?<rkey>[^/]+)/i->RegExp.test(
        UrlBindings.make(url)->UrlBindings.pathname,
      )
    } catch {
    | _ => false
    }
  } else {
    false
  }

let isBskyListUrl = url =>
  if isBskyAppUrl(url) {
    try {
      /profile\/(?<name>[^/]+)\/lists\/(?<rkey>[^/]+)/i->RegExp.test(
        UrlBindings.make(url)->UrlBindings.pathname,
      )
    } catch {
    | _ =>
      Console.error2("Unexpected error in isBskyListUrl()", url)
      false
    }
  } else {
    false
  }

let isBskyStartUrl = url =>
  if isBskyAppUrl(url) {
    try {
      /start\/(?<name>[^/]+)\/(?<rkey>[^/]+)/i->RegExp.test(
        UrlBindings.make(url)->UrlBindings.pathname,
      )
    } catch {
    | _ =>
      Console.error2("Unexpected error in isBskyStartUrl()", url)
      false
    }
  } else {
    false
  }

let isBskyStarterPackUrl = url =>
  if isBskyAppUrl(url) {
    try {
      /starter-pack\/(?<name>[^/]+)\/(?<rkey>[^/]+)/i->RegExp.test(
        UrlBindings.make(url)->UrlBindings.pathname,
      )
    } catch {
    | _ =>
      Console.error2("Unexpected error in isBskyStartUrl()", url)
      false
    }
  } else {
    false
  }

// Invite codes are 7 alphanumeric characters long, supporting up to 10 here.
let chatInviteCodeRegex = /^\/chat\/([a-zA-Z0-9]{7,10})$/

let getChatInviteCodeFromUrl = url => {
  let pathname = if isBskyAppUrl(url) {
    try Some(UrlBindings.make(url)->UrlBindings.pathname) catch {
    | _ => None
    }
  } else if url->String.startsWith("/") {
    let path = url->String.split("?")->Array.get(0)->Option.getOr("")
    Some(path->String.split("#")->Array.get(0)->Option.getOr(""))
  } else {
    None
  }
  switch pathname {
  | Some(path) =>
    switch chatInviteCodeRegex->RegExp.exec(path) {
    | Some(result) =>
      switch result->RegExp.Result.matches {
      | [Some(code)] => Some(code)
      | _ => None
      }
    | None => None
    }
  | None => None
  }
}

let isBskyChatInviteUrl = url => getChatInviteCodeFromUrl(url)->Option.isSome

let isBskyDownloadUrl = url =>
  !isExternalUrl(url) && (url == "/download" || url->String.startsWith("/download?"))

let isShortLink = url => url->String.startsWith("https://go.bsky.app/")

let shortLinkToHref = url =>
  try {
    let urlp = UrlBindings.make(url)
    // Only Starter Packs are supported for now.
    let parts = urlp->UrlBindings.pathname->String.split("/")->Array.filter(part => part != "")
    switch parts {
    | [part] => `/starter-pack-short/${part}`
    | _ => url
    }
  } catch {
  | JsExn(error) =>
    logger->logError("Failed to parse possible short link", {safeMessage: error})
    url
  | _ => url
  }

let convertBskyAppUrlIfNeeded = url =>
  if isBskyAppUrl(url) {
    try {
      let urlp = UrlBindings.make(url)
      if isBskyStartUrl(url) {
        urlp->UrlBindings.pathname->StarterPack.startUriToStarterPackUri
      } else {
        urlp->UrlBindings.pathname ++ urlp->UrlBindings.search
      }
    } catch {
    | JsExn(error) =>
      Console.error2("Unexpected error in convertBskyAppUrlIfNeeded()", error)
      url
    | _ => url
    }
  } else if isShortLink(url) {
    // Native handles the short link; web handles the 301.
    shortLinkToHref(url)
  } else {
    url
  }

let listUriToHref = url =>
  try {
    let atUri = UrlBindings.atUri(url)
    let hostname = atUri->UrlBindings.hostname
    let rkey = atUri->UrlBindings.rkey
    `/profile/${hostname}/lists/${rkey}`
  } catch {
  | _ => ""
  }

let feedUriToHref = url =>
  try {
    let atUri = UrlBindings.atUri(url)
    let hostname = atUri->UrlBindings.hostname
    let rkey = atUri->UrlBindings.rkey
    `/profile/${hostname}/feed/${rkey}`
  } catch {
  | _ => ""
  }

/** Returns an at-uri only when it points to a post. */
let parsePostAtUri = uri =>
  switch uri {
  | Nullable.Value(uri) if uri != "" =>
    try {
      let urip = UrlBindings.atUri(uri)
      if urip->UrlBindings.collection != "app.bsky.feed.post" || urip->UrlBindings.rkey == "" {
        None
      } else {
        Some(urip->UrlBindings.atUriToString)
      }
    } catch {
    | _ => None
    }
  | _ => None
  }

type postOptions = {handle: Nullable.t<string>}

let postUriToRelativePath = (uri, options: Nullable.t<postOptions>) =>
  try {
    let urip = UrlBindings.atUri(uri)
    let hostname = urip->UrlBindings.hostname
    let rkey = urip->UrlBindings.rkey
    let handleOrDid = switch options {
    | Value(options) =>
      switch options.handle {
      | Value(handle) if handle != "" && !isInvalidHandle(handle) => handle
      | _ => hostname
      }
    | _ => hostname
    }
    Some(`/profile/${handleOrDid}/post/${rkey}`)
  } catch {
  | _ => None
  }

/** Returns a lowercase domain hostname if the label is a valid URL. */
let labelToDomain = label =>
  if /\s/->RegExp.test(label) {
    None
  } else {
    try {
      Some(UrlBindings.make(label)->UrlBindings.urlHostname->String.toLowerCase)
    } catch {
    | _ =>
      try Some(
        UrlBindings.make("https://" ++ label)->UrlBindings.urlHostname->String.toLowerCase,
      ) catch {
      | _ => None
      }
    }
  }

let isPossiblyAUrl = str => {
  let str = str->String.trim->String.toLowerCase
  if str->String.startsWith("http://") || str->String.startsWith("https://") {
    true
  } else {
    switch str->String.splitByRegExp(/[\s\/]/)->Array.get(0) {
    | Some(Some(firstWord)) => isValidDomain(firstWord)
    | _ => false
    }
  }
}

/**
 * Checks if the label in the post text matches the host of the link facet.
 * Preserve the existing warning policy, including relative paths and #.
 */
let linkRequiresWarning = (uri, label) => {
  let labelDomain = labelToDomain(label)
  if isRelativeUrl(uri) || uri == "#" {
    false
  } else {
    switch try Some(UrlBindings.make(uri)) catch {
    | _ => None
    } {
    | None => true
    | Some(urip) =>
      let host = urip->UrlBindings.urlHostname->String.toLowerCase
      if isTrustedUrl(uri) {
        switch labelDomain {
        | Some(domain) => domain != "" && domain != host && isPossiblyAUrl(domain)
        | None => false
        }
      } else {
        switch labelDomain {
        | Some(domain) => domain == "" || domain != host
        | None => true
        }
      }
    }
  }
}

type tldts
type tldtsOptions = {allowPrivateDomains: bool}

type tldtsResult = {
  domain: Nullable.t<string>,
  subdomain: Nullable.t<string>,
  isIcann: Nullable.t<bool>,
  isPrivate: Nullable.t<bool>,
}

@send external parseDomain: (tldts, string, tldtsOptions) => tldtsResult = "parse"

let flag = (value: Nullable.t<bool>) =>
  switch value {
  | Value(true) => true
  | _ => false
  }

/** Uses the lazy-injected tldts module to split registrable domain/subdomain. */
let splitApexDomain = (hostname, dynamicTldts) => {
  let parsed = dynamicTldts->parseDomain(hostname, {allowPrivateDomains: true})
  switch parsed.domain {
  | Value(domain) if domain != "" && (flag(parsed.isIcann) || flag(parsed.isPrivate)) =>
    let subdomain = switch parsed.subdomain {
    | Value(subdomain) if subdomain != "" => subdomain ++ "."
    | _ => ""
    }
    (subdomain, domain)
  | _ => ("", hostname)
  }
}

let createBskyAppAbsoluteUrl = path => {
  let sanitizedPath = path->String.replace(bskyAppHost, "")->String.replaceRegExp(/^\/+/, "")
  bskyAppHost->String.replaceRegExp(/\/$/, "") ++ "/" ++ sanitizedPath
}

let createProxiedUrl = url =>
  switch try Some(UrlBindings.make(url)) catch {
  | _ => None
  } {
  | Some(u) =>
    let protocol = u->UrlBindings.protocol
    if protocol != "http:" && protocol != "https:" {
      url
    } else {
      `https://go.bsky.app/redirect?u=${encodeURIComponent(url)}`
    }
  | None => url
  }

let getHostnameFromUrl = url =>
  try Null.make(UrlBindings.makeInput(url)->UrlBindings.urlHostname) catch {
  | _ => Null.null
  }

let getServiceAuthAudFromUrl = url =>
  switch getHostnameFromUrl(url) {
  | Value(hostname) if hostname != "" => Null.make(`did:web:${hostname}`)
  | _ => Null.null
  }

let definitelyUrl = maybeUrl =>
  try {
    if maybeUrl->String.endsWith(".") {
      Null.null
    } else {
      let maybeUrl = if (
        !(maybeUrl->String.startsWith("https://")) && !(maybeUrl->String.startsWith("http://"))
      ) {
        "https://" ++ maybeUrl
      } else {
        maybeUrl
      }
      let url = UrlBindings.make(maybeUrl)
      let labels = url->UrlBindings.urlHostname->String.split(".")
      if labels->Array.length < 2 {
        Null.null
      } else {
        switch labels->Array.get(labels->Array.length - 1) {
        | Some(tld) if /^[a-z]{2,}$/i->RegExp.test(tld) => Null.make(url->UrlBindings.urlToString)
        | _ => Null.null
        }
      }
    }
  } catch {
  | _ => Null.null
  }
