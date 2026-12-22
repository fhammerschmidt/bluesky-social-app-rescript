type logoName = [
  | #BackerKit
  | #BigCartel
  | #Boosty
  | #Booth
  | #BuyMeACoffee
  | #CashApp
  | #Chuffed
  | #Crowdfundr
  | #Donorbox
  | #Etsy
  | #Fourthwall
  | #Givebutter
  | #GiveSendGo
  | #GoFundMe
  | #Github
  | #Gumroad
  | #Indiegogo
  | #Inprint
  | #ItchIo
  | #JustGiving
  | #Kickstarter
  | #KoFi
  | #Liberapay
  | #OpenCollective
  | #Patreon
  | #PayPal
  | #PixivFanbox
  | #Redbubble
  | #Skeb
  | #Stripe
  | #Substack
  | #Throne
  | #Venmo
  | #Vgen
  | #Zeffy
]

type supportProvider = {name: string, logo: logoName, domain: string, pathPrefix?: string}

// Recognized support platforms, matching the bundled community logos.
let supportProviders: array<supportProvider> = [
  {name: "BackerKit", logo: #BackerKit, domain: "backerkit.com"},
  {name: "Big Cartel", logo: #BigCartel, domain: "bigcartel.com"},
  {name: "Boosty", logo: #Boosty, domain: "boosty.to"},
  {name: "BOOTH", logo: #Booth, domain: "booth.pm"},
  {name: "Buy Me a Coffee", logo: #BuyMeACoffee, domain: "buymeacoffee.com"},
  {name: "Cash App", logo: #CashApp, domain: "cash.app"},
  {
    name: "Chuffed",
    logo: #Chuffed,
    domain: "chuffed.org",
    pathPrefix: "/campaign/",
  },
  {
    name: "Chuffed",
    logo: #Chuffed,
    domain: "chuffed.org",
    pathPrefix: "/project/",
  },
  {name: "Crowdfundr", logo: #Crowdfundr, domain: "crowdfundr.com"},
  {name: "Donorbox", logo: #Donorbox, domain: "donorbox.org"},
  {name: "Etsy", logo: #Etsy, domain: "etsy.com"},
  {name: "Fourthwall", logo: #Fourthwall, domain: "fourthwall.com"},
  {name: "Givebutter", logo: #Givebutter, domain: "givebutter.com"},
  {name: "GiveSendGo", logo: #GiveSendGo, domain: "givesendgo.com"},
  {name: "GoFundMe", logo: #GoFundMe, domain: "gofundme.com"},
  {
    name: "GitHub Sponsors",
    logo: #Github,
    domain: "github.com",
    pathPrefix: "/sponsors/",
  },
  {name: "Gumroad", logo: #Gumroad, domain: "gumroad.com"},
  {name: "Indiegogo", logo: #Indiegogo, domain: "indiegogo.com"},
  {
    name: "INPRNT",
    logo: #Inprint,
    domain: "inprnt.com",
    pathPrefix: "/gallery/",
  },
  {name: "itch.io", logo: #ItchIo, domain: "itch.io"},
  {name: "JustGiving", logo: #JustGiving, domain: "justgiving.com"},
  {name: "Kickstarter", logo: #Kickstarter, domain: "kickstarter.com"},
  {name: "Ko-fi", logo: #KoFi, domain: "ko-fi.com"},
  {name: "Liberapay", logo: #Liberapay, domain: "liberapay.com"},
  {
    name: "Open Collective",
    logo: #OpenCollective,
    domain: "opencollective.com",
  },
  {name: "Patreon", logo: #Patreon, domain: "patreon.com"},
  {
    name: "PayPal",
    logo: #PayPal,
    domain: "paypal.com",
    pathPrefix: "/paypalme/",
  },
  {name: "PayPal", logo: #PayPal, domain: "paypal.me"},
  {name: "pixivFANBOX", logo: #PixivFanbox, domain: "fanbox.cc"},
  {name: "Redbubble", logo: #Redbubble, domain: "redbubble.com"},
  {name: "Skeb", logo: #Skeb, domain: "skeb.jp"},
  {name: "Stripe", logo: #Stripe, domain: "buy.stripe.com"},
  {name: "Stripe", logo: #Stripe, domain: "donate.stripe.com"},
  {name: "Substack", logo: #Substack, domain: "substack.com"},
  {name: "Throne", logo: #Throne, domain: "throne.com"},
  {name: "Venmo", logo: #Venmo, domain: "venmo.com"},
  {name: "VGen", logo: #Vgen, domain: "vgen.co"},
  {name: "Zeffy", logo: #Zeffy, domain: "zeffy.com"},
]

// General-purpose shorteners, not provider-specific brand links.
let shortenerDomains = [
  "aceimg.in",
  "acel.me",
  "adf.ly",
  "bit.ly",
  "bitly.com",
  "bl.ink",
  "buff.ly",
  "clck.ru",
  "cutt.ly",
  "fc-lc.xyz",
  "goo.gl",
  "goto.now",
  "is.gd",
  "link2.fm",
  "ln.run",
  "lnk.ua",
  "lnkd.in",
  "n9.cl",
  "onlylinks.cc",
  "ow.ly",
  "psee.io",
  "rb.gy",
  "rebrand.ly",
  "rg.by",
  "s.id",
  "short.do",
  "short.gy",
  "shorten.as",
  "shorten.ee",
  "shorten.is",
  "shorten.so",
  "shorten.tv",
  "shorten.world",
  "shorter.me",
  "shortn.icu",
  "shorturl.at",
  "shorturl.lt",
  "shorturl.ly",
  "slicedrve.in",
  "slnt.to",
  "smarturl.lt",
  "smarturl.my",
  "sprl.me",
  "sw.run",
  "t.co",
  "t.ly",
  "tiny.cc",
  "tinyurl.com",
  "urlr.me",
  "v.gd",
  "vdey.in",
  "videy.at",
  "videy.lt",
  "videy.my",
  "x.gd",
  "zig.ht",
]

module Url = Bindings.Url
let normalizeProfileLinkUrl = input => UrlHelpers.definitelyUrl(input->String.trim)

let parseWebUrl = url =>
  try {
    let parsed = Url.make(url)
    if parsed->Url.protocol == "https:" || parsed->Url.protocol == "http:" {
      Some(parsed)
    } else {
      None
    }
  } catch {
  | _ => None
  }

let hostMatchesDomain = (host, domain) => host == domain || host->String.endsWith(`.${domain}`)

let isAccountUrl = (parsed, provider: supportProvider) => {
  let host = parsed->Url.hostname->String.toLowerCase
  let path = parsed->Url.pathname->String.toLowerCase->String.replaceRegExp(/\/+$/, "")
  switch provider.pathPrefix {
  | Some(prefix) if Bindings.JsValue.isTruthy(prefix) =>
    path->String.startsWith(`${prefix->String.replaceRegExp(/\/+$/, "")}/`)
  | _ => (host != provider.domain && host != `www.${provider.domain}`) || path->String.length > 0
  }
}

let getSupportProvider = url =>
  switch parseWebUrl(url) {
  | None => None
  | Some(parsed) =>
    let host = parsed->Url.hostname->String.toLowerCase
    supportProviders->Array.find(provider =>
      hostMatchesDomain(host, provider.domain) && isAccountUrl(parsed, provider)
    )
  }

let isInsecureLink = url =>
  switch parseWebUrl(url) {
  | Some(parsed) => parsed->Url.protocol == "http:"
  | None => false
  }

let isShortenerLink = url =>
  switch parseWebUrl(url) {
  | None => false
  | Some(parsed) =>
    let host = parsed->Url.hostname->String.toLowerCase
    shortenerDomains->Array.some(domain => hostMatchesDomain(host, domain))
  }

let formatLinkUrl = url =>
  url->String.replaceRegExp(/^https?:\/\/(www\.)?/i, "")->String.replaceRegExp(/\/$/, "")

let getLinkHost = url =>
  try Url.make(url)->Url.hostname->String.replaceRegExp(/^www\./, "") catch {
  | _ => url
  }

type validation = {
  url: Null.t<string>,
  provider: option<supportProvider>,
  isEmpty: bool,
  isShortener: bool,
  isInsecure: bool,
}

let validateLinkInput = input => {
  let trimmed = input->String.trim
  let url = trimmed != "" ? normalizeProfileLinkUrl(trimmed) : Null.null
  let urlOption = url->Null.toOption
  {
    url,
    provider: switch urlOption {
    | Some(url) if Bindings.JsValue.isTruthy(url) => getSupportProvider(url)
    | _ => None
    },
    isEmpty: trimmed->String.length == 0,
    isShortener: switch urlOption {
    | Some(url) if Bindings.JsValue.isTruthy(url) => isShortenerLink(url)
    | _ => false
    },
    isInsecure: /^http:/i->RegExp.test(trimmed) ||
      switch urlOption {
      | Some(url) if Bindings.JsValue.isTruthy(url) => isInsecureLink(url)
      | _ => false
      },
  }
}
