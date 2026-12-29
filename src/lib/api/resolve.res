module Types = ResolveApiTypes
module Api = ResolveApiUi
module Client = RescriptAtproto.Client
module AtUri = RescriptAtproto.AtUri
module Pack = RescriptAtproto.StarterPackView
module Url = Bindings.Url
module Value = JsValue

let \"EmbeddingDisabledError" = Api.embeddingDisabledErrorClass

let imageToThumb = async imageUri =>
  try {
    let img = await Api.downloadAndResize(
      dict{
        "uri": Value.toUnknown(imageUri),
        ...Api.imageSizeConfig,
        "timeout": Value.toUnknown(15000),
      },
    )
    switch img {
    | Nullable.Value(img) if Value.isTruthy(img) =>
      Some(await ComposerImageState.createComposerImage(img))
    | _ => None
    }
  } catch {
  | _ => None
  }

let getFileSlug = url =>
  switch url {
  | Some(url) if Value.isTruthy(url) =>
    switch url->String.split("/")->Array.pop {
    | Some(filename) if Value.isTruthy(filename) =>
      let dotIndex = String.lastIndexOf(filename, ".")
      dotIndex > 0 ? Some(String.slice(filename, ~start=0, ~end=dotIndex)) : None
    | _ => None
    }
  | _ => None
  }

let resolveGif = async (gif: GifPickerTypes.gif): Types.externalLink => {
  let gifUrl = gif.media_formats.gif.url
  let params = Url.emptyParams()
  let (width, height) = gif.media_formats.gif.dims
  Url.set(params, "hh", Value.toString(height))
  Url.set(params, "ww", Value.toString(width))
  // Klipy's format-specific filename slugs travel with the GIF URL.
  try {
    let url = Url.make(gifUrl)
    if Url.hostname(url) == "static.klipy.com" {
      let mp4Slug = getFileSlug(
        gif.media_formats.mp4->Option.filter(Value.isTruthy)->Option.map(media => media.url),
      )
      let webmSlug = getFileSlug(
        gif.media_formats.webm->Option.filter(Value.isTruthy)->Option.map(media => media.url),
      )
      mp4Slug->Option.forEach(slug => Url.set(params, "mp4", slug))
      webmSlug->Option.forEach(slug => Url.set(params, "webm", slug))
    }
  } catch {
  | _ => ()
  }
  let uri = gifUrl ++ "?" ++ Url.paramsToString(params)
  let altText = Value.isTruthy(gif.content_description) ? gif.content_description : gif.title
  {
    tag: #"external",
    uri,
    title: altText,
    description: GifDescription.createGIFDescription(altText, None),
    thumb: await imageToThumb(gif.media_formats.preview.url),
  }
}

let getAuthorDid = author =>
  switch author {
  | Nullable.Value(author) if Value.isTruthy(author) =>
    try {
      let uri = AtUri.make(author)
      !String.startsWith(AtUri.host(uri), "did:") ||
      Value.isTruthy(AtUri.collection(uri)) ||
      Value.isTruthy(AtUri.rkey(uri))
        ? None
        : Some(AtUri.host(uri))
    } catch {
    | _ => None
    }
  | _ => None
  }

let resolveExternal = uri => {
  let telemetry = ref(None)
  Api.resolveExternalNative(
    () =>
      Api.getLinkMeta(uri, None, () => {
        let preview = Api.createLinkPreviewTelemetry()
        telemetry := Some(preview)
        preview.startMetadata()
      }),
    result => {
      telemetry.contents->Option.forEach(t => t.finishMetadata(Value.isTruthy(result.image)))
      if Value.isTruthy(result.image) {
        telemetry.contents->Option.forEach(t => t.startThumbnail())
      }
      Value.isTruthy(result.image) ? Some(imageToThumb(Api.image(result))) : None
    },
    (result, thumb) => {
      telemetry.contents->Option.forEach(t =>
        t.finish(
          Value.isTruthy(result.error)
            ? #metadata_error
            : !Value.isTruthy(result.image)
            ? #no_image
            : Value.isTruthy(thumb)
            ? #success
            : #thumbnail_error,
        )
      )
      let uri = result.url
      let preview: Types.previewExternalLink = {
        tag: #"external",
        uri,
        title: result.title->Nullable.toOption->Option.getOr(""),
        description: result.description->Nullable.toOption->Option.getOr(""),
        thumb,
        authorDid: getAuthorDid(result.author),
        associatedRefs: result.associatedRefs,
        view: result.view,
        data: result.data,
      }
      (preview :> Types.externalLink)
    },
    () => telemetry.contents->Option.forEach(t => t.finish(#error)),
  )
}

let getPost = async (appviewClient, uri) => {
  let urip = AtUri.make(AtUri.uriStringToString(uri))
  if !String.startsWith(AtUri.host(urip), "did:") {
    let data = await Client.call(appviewClient, Api.resolveHandle, {handle: AtUri.host(urip)})
    AtUri.setHost(urip, data.did)
  }
  let data = await Client.call(appviewClient, Api.getPosts, {uris: [AtUri.toString(urip)]})
  if Value.isTruthy(data.posts->Array.getUnsafe(0)) {
    data.posts->Array.getUnsafe(0)
  } else {
    JsExn.throw(JsError.make("getPost: post not found"))
  }
}

let fetchDid = async (appviewClient, identifier) =>
  if !String.startsWith(identifier, "did:") {
    let data = await Client.call(appviewClient, Api.resolveHandle, {handle: identifier})
    data.did
  } else {
    identifier
  }

let postResult = view => {
  let raw: Types.postRecord = {
    tag: #record,
    record: {cid: RescriptAtproto.PostView.cid(view), uri: RescriptAtproto.PostView.uri(view)},
    kind: #post,
    view,
  }
  (raw :> Types.resolvedLink)
}

let feedResult = view => {
  let raw: Types.feedRecord = {
    tag: #record,
    record: {uri: RescriptAtproto.FeedView.uri(view), cid: RescriptAtproto.FeedView.cid(view)},
    kind: #feed,
    view,
  }
  (raw :> Types.resolvedLink)
}

let listResult = view => {
  let raw: Types.listRecord = {
    tag: #record,
    record: {uri: RescriptAtproto.Graph.listUri(view), cid: RescriptAtproto.Graph.listCid(view)},
    kind: #list,
    view,
  }
  (raw :> Types.resolvedLink)
}

let packResult = view => {
  let raw: Types.packRecord = {
    tag: #record,
    record: {uri: Pack.uri(view), cid: Pack.cid(view)},
    kind: #"starter-pack",
    view,
  }
  (raw :> Types.resolvedLink)
}

let resolveLink = Types.assimilate(async ({appviewClient, chatClient}: Types.clients, uri) => {
  let uri = UrlHelpers.isShortLink(uri) ? await Api.resolveShortLink(uri) : uri
  if UrlHelpers.isBskyPostUrl(uri) {
    let uri = UrlHelpers.convertBskyAppUrlIfNeeded(uri)
    let pieces = uri->String.split("/")->Array.filter(Value.isTruthy)
    let recordUri = UrlHelpers.makeRecordUri(
      pieces->Array.getUnsafe(1),
      "app.bsky.feed.post",
      pieces->Array.getUnsafe(3),
    )
    let post = await getPost(appviewClient, recordUri)
    if (
      RescriptAtproto.PostView.viewer(post)
      ->Nullable.toOption
      ->Option.mapOr(false, viewer => Value.isTruthy(viewer.embeddingDisabled))
    ) {
      JsExn.throw(Api.embeddingDisabled())
    }
    Types.Immediate(postResult(post))
  } else if UrlHelpers.isBskyCustomFeedUrl(uri) {
    let uri = UrlHelpers.convertBskyAppUrlIfNeeded(uri)
    let pieces = uri->String.split("/")->Array.filter(Value.isTruthy)
    let did = await fetchDid(appviewClient, pieces->Array.getUnsafe(1))
    let feed = UrlHelpers.makeRecordUri(did, "app.bsky.feed.generator", pieces->Array.getUnsafe(3))
    let data = await Client.call(appviewClient, Api.getFeedGenerator, {feed: feed})
    Types.Immediate(feedResult(data.view))
  } else if UrlHelpers.isBskyListUrl(uri) {
    let uri = UrlHelpers.convertBskyAppUrlIfNeeded(uri)
    let pieces = uri->String.split("/")->Array.filter(Value.isTruthy)
    let did = await fetchDid(appviewClient, pieces->Array.getUnsafe(1))
    let list = UrlHelpers.makeRecordUri(did, "app.bsky.graph.list", pieces->Array.getUnsafe(3))
    let data = await Client.call(appviewClient, Api.getList, {list: list})
    Types.Immediate(listResult(data.list))
  } else {
    switch UrlHelpers.getChatInviteCodeFromUrl(uri) {
    | Some(code) if Value.isTruthy(code) =>
      let data = await Client.call(chatClient, Api.getJoinLinkPreviews, {codes: [code]})
      let result: Types.inviteLink = {
        tag: #"chat-invite",
        uri,
        code,
        view: data.joinLinkPreviews->Array.getUnsafe(0),
      }
      Types.Immediate(result :> Types.resolvedLink)
    | _ =>
      if UrlHelpers.isBskyStartUrl(uri) || UrlHelpers.isBskyStarterPackUrl(uri) {
        switch StarterPack.parseStarterPackUri(Nullable.make(uri)) {
        | Null.Value(parsed) =>
          let did = await fetchDid(appviewClient, parsed.name)
          let starterPack = StarterPack.createStarterPackUri({did, rkey: parsed.rkey})
          let data = await Client.call(
            appviewClient,
            Api.getStarterPack,
            {starterPack: starterPack},
          )
          Types.Immediate(packResult(data.starterPack))
        | Null.Null =>
          JsExn.throw(
            JsError.make("Unexpectedly called getStarterPackAsEmbed with a non-starterpack url"),
          )
        }
      } else {
        Types.Awaited(resolveExternal(uri))
      }
    }
  }
})
