module Url = Bindings.Url
type logger
@module("#/logger") external logger: logger = "logger"
@send external debug: (logger, string) => unit = "debug"

/** Rewrites a recognized provider CDN to its corresponding proxy. */
let gifPreviewUrl = gifUrl =>
  try {
    let url = Url.make(gifUrl)
    switch url->Url.hostname {
    | "media.tenor.com" =>
      url->Url.setHostname("t.gifs.bsky.app")
      url->Url.href
    | "static.klipy.com" =>
      url->Url.setHostname("k.gifs.bsky.app")
      url->Url.href
    | _ => gifUrl
    }
  } catch {
  | _ =>
    logger->debug("invalid url passed to gifPreviewUrl()")
    ""
  }

/** Only URL construction is caught; the subsequent hostname write retains
    the original JavaScript error behavior. */
let klipyUrlToBskyGifUrl = klipyUrl => {
  let parsed = try Some(Url.make(klipyUrl)) catch {
  | _ =>
    logger->debug("invalid url passed to klipyUrlToBskyGifUrl()")
    None
  }
  switch parsed {
  | Some(url) =>
    url->Url.setHostname("k.gifs.bsky.app")
    url->Url.href
  | None => ""
  }
}
