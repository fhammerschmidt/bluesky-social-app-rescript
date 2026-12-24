type shortLink = {url: string}

// Both branches erase to their native representation, and a JavaScript
// async function adopts the returned Promise without an extra await.
@unboxed
type returned = Immediate(shortLink) | Awaited(Bindings.JsPromise.nativePromise<shortLink>)

external assimilate: (string => promise<returned>) => string => promise<shortLink> = "%identity"

@send
external shortLinkJson: Bindings.Fetch.response => Bindings.JsPromise.nativePromise<shortLink> =
  "json"

let useShortenLink = () =>
  assimilate(async inputUrl => {
    let url = Bindings.Url.make(inputUrl)
    let res = await Bindings.Fetch.postJson(
      "https://go.bsky.app/link",
      {
        method: #POST,
        body: Bindings.JsObject.stringify(
          Bindings.JsValue.toUnknown(dict{"path": Bindings.Url.pathname(url)}),
        ),
        headers: dict{"Content-Type": "application/json"},
      },
    )
    if !Bindings.Fetch.ok(res) {
      ProfileListMenuUi.logSafeError(
        "Failed to shorten link",
        {safeMessage: Bindings.JsValue.toUnknown(Bindings.Fetch.status(res))},
      )
      Immediate({url: inputUrl})
    } else {
      Awaited(shortLinkJson(res))
    }
  })
