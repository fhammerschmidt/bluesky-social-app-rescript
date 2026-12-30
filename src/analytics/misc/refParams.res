// Referral parameters are captured at page load and retained for seven days.
let storageKey = "bsky.analytics.refParams"
let ttl = 7.0 * 24.0 * 60.0 * 60.0 * 1000.0
type refParams = {src: string, url: string, timestamp: float}
let localStorage = () => BrowserGeometry.windowLocalStorage(BrowserNavigation.globalWindow)
let removeStored = () => BrowserStorage.removeItem(localStorage(), storageKey)

let getStoredRefParams = now => {
  switch BrowserStorage.getItem(localStorage(), storageKey) {
  | Null.Value(value) if value !== "" =>
    let parsed = try Some(JSON.parseOrThrow(value)) catch {
    | _ => None
    }
    let valid = switch parsed {
    | Some(JSON.Object(body)) =>
      switch (Dict.get(body, "src"), Dict.get(body, "url"), Dict.get(body, "timestamp")) {
      | (Some(JSON.String(src)), Some(JSON.String(url)), Some(JSON.Number(timestamp)))
        if (src !== "" || url !== "") &&
        JsValue.isFiniteNumber(timestamp) &&
        timestamp > 0.0 &&
        timestamp <= now &&
        now - timestamp < ttl =>
        Some({src, url, timestamp})
      | _ => None
      }
    | _ => None
    }
    if Option.isNone(valid) {
      removeStored()
    }
    valid
  | _ => None
  }
}

let (src, url) = if AppEnv.isWeb {
  let params = Url.params(BrowserLocation.search)
  let src = Url.get(params, "ref_src")->Null.toOption->Option.getOr("")
  let url = decodeURIComponent(Url.get(params, "ref_url")->Null.toOption->Option.getOr(""))
  try {
    let now = Date.now()
    let stored = getStoredRefParams(now)
    if src !== "" || url !== "" {
      if !Option.mapOr(stored, false, previous => previous.src === src && previous.url === url) {
        BrowserStorage.setItem(
          localStorage(),
          storageKey,
          Nullable.make(JsObject.stringify(JsValue.toUnknown({src, url, timestamp: now}))),
        )
      }
      (src, url)
    } else {
      switch stored {
      | Some({src, url}) => (src, url)
      | None => (src, url)
      }
    }
  } catch {
  // localStorage may be unavailable; preserve current URL attribution.
  | _ => (src, url)
  }
} else {
  ("", "")
}
