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
    Bindings.Url.makeInputWithBase(url, base)->ignore
    true
  } catch {
  | _ => false
  }

let isValidDomain = str =>
  switch Bindings.Tlds.values->Array.find(tld => {
    let i = str->String.lastIndexOf(tld)
    i != -1 && str->String.charAt(i - 1) == "." && i == str->String.length - tld->String.length
  }) {
  | Some(tld) => tld != ""
  | None => false
  }

let makeRecordUri = (didOrName, collection, rkey) => {
  let urip = RescriptAtproto.AtUri.make("at://placeholder.placeholder/")
  urip->RescriptAtproto.AtUri.setHost(didOrName)
  urip->RescriptAtproto.AtUri.setCollection(collection)
  urip->RescriptAtproto.AtUri.setRkey(rkey)
  urip->RescriptAtproto.AtUri.toString
}

let toNiceDomain = url =>
  try {
    let urlp = Bindings.Url.make(url)
    let host = urlp->Bindings.Url.host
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
    let urlp = Bindings.Url.make(url)
    let protocol = urlp->Bindings.Url.protocol
    if protocol != "http:" && protocol != "https:" {
      url
    } else {
      let pathname = urlp->Bindings.Url.pathname
      let path =
        if pathname == "/" {
          ""
        } else {
          pathname
        } ++
        urlp->Bindings.Url.search ++
        urlp->Bindings.Url.hash
      if path->String.length > 15 {
        urlp->Bindings.Url.host ++ path->String.slice(~start=0, ~end=13) ++ "..."
      } else {
        urlp->Bindings.Url.host ++ path
      }
    }
  } catch {
  | _ => url
  }

let toShareUrl = url =>
  if !(url->String.startsWith("https")) {
    let urlp = Bindings.Url.make("https://bsky.app")
    urlp->Bindings.Url.setPathname(url)
    urlp->Bindings.Url.toString
  } else {
    url
  }

let toBskyAppUrl = url => Bindings.Url.makeWithBase(url, bskyAppHost)->Bindings.Url.toString

let toNiceHostingUrl = url =>
  try {
    let urlp = Bindings.Url.make(url)
    let host = urlp->Bindings.Url.host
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
    let host = Bindings.Url.make(url)->Bindings.Url.host
    host == Bindings.Url.make(bskyService)->Bindings.Url.host ||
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
        Bindings.Url.make(url)->Bindings.Url.pathname,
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
        Bindings.Url.make(url)->Bindings.Url.pathname,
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
        Bindings.Url.make(url)->Bindings.Url.pathname,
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
        Bindings.Url.make(url)->Bindings.Url.pathname,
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
        Bindings.Url.make(url)->Bindings.Url.pathname,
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
    try Some(Bindings.Url.make(url)->Bindings.Url.pathname) catch {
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
    let urlp = Bindings.Url.make(url)
    // Only Starter Packs are supported for now.
    let parts = urlp->Bindings.Url.pathname->String.split("/")->Array.filter(part => part != "")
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
      let urlp = Bindings.Url.make(url)
      if isBskyStartUrl(url) {
        urlp->Bindings.Url.pathname->StarterPack.startUriToStarterPackUri
      } else {
        urlp->Bindings.Url.pathname ++ urlp->Bindings.Url.search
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
    let atUri = RescriptAtproto.AtUri.make(url)
    let hostname = atUri->RescriptAtproto.AtUri.hostname
    let rkey = atUri->RescriptAtproto.AtUri.rkey
    `/profile/${hostname}/lists/${rkey}`
  } catch {
  | _ => ""
  }

let feedUriToHref = url =>
  try {
    let atUri = RescriptAtproto.AtUri.make(url)
    let hostname = atUri->RescriptAtproto.AtUri.hostname
    let rkey = atUri->RescriptAtproto.AtUri.rkey
    `/profile/${hostname}/feed/${rkey}`
  } catch {
  | _ => ""
  }

/** Returns an at-uri only when it points to a post. */
let parsePostAtUri = uri =>
  switch uri {
  | Nullable.Value(uri) if uri != "" =>
    try {
      let urip = RescriptAtproto.AtUri.make(uri)
      if (
        urip->RescriptAtproto.AtUri.collection != "app.bsky.feed.post" ||
          urip->RescriptAtproto.AtUri.rkey == ""
      ) {
        None
      } else {
        Some(urip->RescriptAtproto.AtUri.toString)
      }
    } catch {
    | _ => None
    }
  | _ => None
  }

type postOptions = {handle: Nullable.t<string>}

let postUriToRelativePath = (uri, options: Nullable.t<postOptions>) =>
  try {
    let urip = RescriptAtproto.AtUri.make(uri)
    let hostname = urip->RescriptAtproto.AtUri.hostname
    let rkey = urip->RescriptAtproto.AtUri.rkey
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
      Some(Bindings.Url.make(label)->Bindings.Url.hostname->String.toLowerCase)
    } catch {
    | _ =>
      try Some(
        Bindings.Url.make("https://" ++ label)->Bindings.Url.hostname->String.toLowerCase,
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
    switch try Some(Bindings.Url.make(uri)) catch {
    | _ => None
    } {
    | None => true
    | Some(urip) =>
      let host = urip->Bindings.Url.hostname->String.toLowerCase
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

let flag = (value: Nullable.t<bool>) =>
  switch value {
  | Value(true) => true
  | _ => false
  }

/** Uses the lazy-injected tldts module to split registrable domain/subdomain. */
let splitApexDomain = (hostname, dynamicTldts) => {
  let parsed = dynamicTldts->Bindings.Tldts.parseWithOptions(hostname, {allowPrivateDomains: true})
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
  switch try Some(Bindings.Url.make(url)) catch {
  | _ => None
  } {
  | Some(u) =>
    let protocol = u->Bindings.Url.protocol
    if protocol != "http:" && protocol != "https:" {
      url
    } else {
      `https://go.bsky.app/redirect?u=${encodeURIComponent(url)}`
    }
  | None => url
  }

let getHostnameFromUrl = url =>
  try Null.make(Bindings.Url.makeInput(url)->Bindings.Url.hostname) catch {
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
      let url = Bindings.Url.make(maybeUrl)
      let labels = url->Bindings.Url.hostname->String.split(".")
      if labels->Array.length < 2 {
        Null.null
      } else {
        switch labels->Array.get(labels->Array.length - 1) {
        | Some(tld) if /^[a-z]{2,}$/i->RegExp.test(tld) => Null.make(url->Bindings.Url.toString)
        | _ => Null.null
        }
      }
    }
  } catch {
  | _ => Null.null
  }
