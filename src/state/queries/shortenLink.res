type shortLink = {url: string}

// Both branches erase to their native representation, and a JavaScript
// async function adopts the returned Promise without an extra await.
@unboxed
type returned = Immediate(shortLink) | Awaited(JsPromise.nativePromise<shortLink>)

external assimilate: (string => promise<returned>) => string => promise<shortLink> = "%identity"

@send
external shortLinkJson: Fetch.response => JsPromise.nativePromise<shortLink> = "json"

let useShortenLink = () =>
  assimilate(async inputUrl => {
    let url = Url.make(inputUrl)
    let res = await Fetch.postJson(
      "https://go.bsky.app/link",
      {
        method: #POST,
        body: JsObject.stringify(JsValue.toUnknown(dict{"path": Url.pathname(url)})),
        headers: dict{"Content-Type": "application/json"},
      },
    )
    if !Fetch.ok(res) {
      ProfileListMenuUi.logSafeError(
        "Failed to shorten link",
        {safeMessage: JsValue.toUnknown(Fetch.status(res))},
      )
      Immediate({url: inputUrl})
    } else {
      Awaited(shortLinkJson(res))
    }
  })
