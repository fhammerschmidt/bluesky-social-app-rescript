module Types = LinkMetaTypes
module Url = Bindings.Url
module Value = Bindings.JsValue

let likelyTypes: Types.likelyTypes = {
  html: 0,
  htmlName: "HTML",
  text: 1,
  textName: "Text",
  image: 2,
  imageName: "Image",
  video: 3,
  videoName: "Video",
  audio: 4,
  audioName: "Audio",
  atpData: 5,
  atpDataName: "AtpData",
  other: 6,
  otherName: "Other",
}

let \"LikelyType" = likelyTypes
let imagePathRegex = /\.(?:apng|avif|bmp|gif|heic|heif|ico|jpe?g|jxl|png|svgz?|tiff?|webp)$/i

let classifyUrl = url =>
  imagePathRegex->RegExp.test(Url.pathname(url)) ? likelyTypes.image : likelyTypes.html

let getLikelyType = input =>
  switch input {
  | Url.String(url) =>
    switch try Some(Url.make(url)) catch {
    | _ => None
    } {
    | Some(url) => classifyUrl(url)
    | None => likelyTypes.other
    }
  | Url.Url(url) => classifyUrl(url)
  }

let getLinkMeta = LinkRequest.create((url, timeout, onFetchStart) => {
  if (
    UrlHelpers.isBskyAppUrl(url) &&
    StarterPack.parseStarterPackUri(Nullable.make(url))->Null.toOption->Option.isNone
  ) {
    LinkRequest.Immediate({value: {Types.likelyType: likelyTypes.atpData, url}})
  } else {
    let url = ref(url)
    let parsed = try {
      let urlp = Url.make(url.contents)
      let urlp = switch EmbedPlayer.getGiphyMetaUri(urlp) {
      | Some(metaUri) if Value.isTruthy(metaUri) =>
        url := metaUri
        Url.make(metaUri)
      | _ => urlp
      }
      Some((urlp, Url.hostname(urlp) == "on.soundcloud.com"))
    } catch {
    | _ => None
    }
    switch parsed {
    | None =>
      LinkRequest.Immediate({
        value: {Types.likelyType: likelyTypes.other, url: url.contents, error: "Invalid URL"},
      })
    | Some((urlp, shouldFollowRedirect)) =>
      let likelyType = classifyUrl(urlp)
      let meta: Types.meta = {likelyType, url: url.contents}
      if likelyType == likelyTypes.image {
        LinkRequest.Immediate({value: meta})
      } else {
        let isExternalUrl =
          (Url.protocol(urlp) == "https:" || Url.protocol(urlp) == "http:") &&
          Url.hostname(urlp) != "bsky.app" &&
          !String.endsWith(Url.hostname(urlp), ".bsky.app")
        let controller = Bindings.Abort.make()
        let timer = Bindings.Timer.setTimeout(
          () => Bindings.Abort.abort(controller),
          Value.isTruthy(timeout) ? timeout : 5000.,
        )
        LinkRequest.Request({
          fetch: () => {
            if isExternalUrl {
              onFetchStart->Option.forEach(start => start())
            }
            Bindings.Fetch.fetch(
              Types.proxy("") ++ Url.encodeURIComponent(url.contents),
              {signal: Bindings.Abort.signal(controller)},
            )
          },
          inspect: _ => None,
          finish: (body: Types.proxyBody) => {
            if body.error != "" {
              JsExn.throw(JsError.make(body.error))
            }
            Types.setDescription(meta, body.description)
            Types.setImage(meta, body.image)
            Types.setAuthor(meta, body.author)
            Types.setTitle(meta, body.title)
            Types.setAssociatedRefs(meta, body.associated_refs)
            let view = body.view
            Types.setView(meta, Value.isTruthy(view) ? view : body.external_view)
            Types.setData(meta, body.data)
            if shouldFollowRedirect {
              meta.url = body.url
            }
            meta
          },
          onError: error => {
            Console.error(error)
            Types.setError(
              meta,
              switch error {
              | Bindings.JsPromise.Error(error) => Bindings.JsPromise.errorToString(error)
              | _ => "Failed to fetch link"
              },
            )
            meta
          },
          cleanup: () => Bindings.Timer.clearTimeout(timer),
        })
      }
    }
  }
})
