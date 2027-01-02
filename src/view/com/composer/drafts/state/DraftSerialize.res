module Wire = RescriptAtproto.DraftWire
module Composer = ComposerDraftTypes

type imageLog = {localRefPath: string, isReusing: bool, sourcePath: string}
type result = {draft: Wire.t, localRefPaths: Map.t<string, string>}

let serializeImages = (images, localRefPaths) =>
  images->Array.map(image => {
    let sourcePath = switch MediaImageTypes.transformed(image) {
    | Nullable.Value(transformed) if JsValue.isTruthy(transformed.path) => transformed.path
    | _ => MediaImageTypes.source(image).path
    }
    let existing = MediaImageTypes.localRefPath(image)
    let isReusing = JsValue.isTruthy(existing)
    let localRefPath = switch existing {
    | Nullable.Value(path) if JsValue.isTruthy(path) => path
    | _ => `image:${Nanoid.nonSecure()}`
    }
    localRefPaths->Map.set(localRefPath, sourcePath)
    DraftLogger.logger.debug(
      "serializing image",
      Some(({localRefPath, isReusing, sourcePath}: imageLog)),
    )
    let image: Wire.image = {
      tag: "app.bsky.draft.defs#draftEmbedImage",
      localRef: {tag: "app.bsky.draft.defs#draftEmbedLocalRef", path: localRefPath},
      alt: ?{MediaImageTypes.alt(image)->Nullable.toOption->Option.filter(JsValue.isTruthy)},
    }
    Nullable.make(image :> Wire.galleryItem)
  })

let serializeVideo = async (videoState: ComposerVideoState.state, localRefPaths) =>
  switch ComposerVideoState.video(videoState) {
  | Nullable.Value(video) if JsValue.isTruthy(video) =>
    let mimeType = JsValue.isTruthy(video.mimeType) ? video.mimeType : "video/mp4"
    let ext = VideoUtil.mimeToExt(mimeType)
    let localRefPath = `video:${mimeType}:${Nanoid.nonSecure()}.${ext}`
    localRefPaths->Map.set(localRefPath, video.uri)
    let captions: array<Wire.caption> = []
    for caption of ComposerVideoState.captions(videoState)->Array.asIterable {
      if JsValue.isTruthy(caption.lang) {
        let content = await ExpoFileSystem.browserText(caption.file)
        captions
        ->Array.push({tag: "app.bsky.draft.defs#draftEmbedCaption", lang: caption.lang, content})
        ->ignore
      }
    }
    let altText = ComposerVideoState.altText(videoState)
    Some(
      (
        {
          tag: "app.bsky.draft.defs#draftEmbedVideo",
          localRef: {tag: "app.bsky.draft.defs#draftEmbedLocalRef", path: localRefPath},
          alt: ?{JsValue.isTruthy(altText) ? Some(altText) : None},
          captions: ?{captions->Array.length > 0 ? Some(captions) : None},
        }: Wire.video
      ),
    )
  | _ => None
  }

let serializeGif = (gif: GifPickerTypes.gif, alt) => {
  let format = JsValue.isTruthy(gif.media_formats.gif)
    ? gif.media_formats.gif
    : gif.media_formats.tinygif
  if !JsValue.isTruthy(format) || !JsValue.isTruthy(format.url) {
    None
  } else {
    let url = Url.make(format.url)
    let params = Url.searchParams(url)
    if JsValue.isTruthy(format.dims) {
      let (width, height) = format.dims
      Url.set(params, "ww", JsValue.toString(width))
      Url.set(params, "hh", JsValue.toString(height))
    }
    if JsValue.isTruthy(alt) {
      Url.set(params, "alt", alt)
    }
    Some(
      ({tag: "app.bsky.draft.defs#draftEmbedExternal", uri: Url.toString(url)}: Wire.externalEmbed),
    )
  }
}

let postDraftToServerPost = async (clients, post: Composer.post, localRefPaths) => {
  let draftPost: Wire.post = {
    tag: "app.bsky.draft.defs#draftPost",
    text: SdkRichText.text(post.richtext),
    topic: ?post.topic,
  }
  let draftPost = if post.labels->Array.length > 0 {
    {
      ...draftPost,
      labels: {
        tag: "com.atproto.label.defs#selfLabels",
        values: post.labels->Array.map((label): Wire.label => {value: (label :> string)}),
      },
    }
  } else {
    draftPost
  }
  let draftPost = switch post.embed.media {
  | Nullable.Value(media) if JsValue.isTruthy(media) =>
    switch media {
    | Composer.Images({images})
    | Gallery({
      images,
    }) => // All current photo drafts use gallery; older image arrays remain readable.
      {
        ...draftPost,
        embedGallery: {
          tag: "app.bsky.draft.defs#draftEmbedGallery",
          items: serializeImages(images, localRefPaths),
        },
      }
    | Video({video}) =>
      switch await serializeVideo(video, localRefPaths) {
      | Some(video) => {...draftPost, embedVideos: [video]}
      | None => draftPost
      }
    | Gif({gif, alt}) =>
      switch serializeGif(gif, alt) {
      | Some(externalEmbed) => {...draftPost, embedExternals: [externalEmbed]}
      | None => draftPost
      }
    }
  | _ => draftPost
  }
  let draftPost = switch post.embed.quote {
  | Nullable.Value(quote) if JsValue.isTruthy(quote) =>
    let resolved = await Resolve.resolveLink(clients, quote.uri)
    if JsValue.isTruthy(resolved) && resolved.tag === #record {
      let record = ResolveApiTypes.resolvedRecord(resolved)
      {
        ...draftPost,
        embedRecords: [
          {tag: "app.bsky.draft.defs#draftEmbedRecord", record: {uri: record.uri, cid: record.cid}},
        ],
      }
    } else {
      draftPost
    }
  | _ => draftPost
  }
  switch post.embed.link {
  | Nullable.Value(link) if JsValue.isTruthy(link) && !JsValue.isTruthy(post.embed.media) => {
      ...draftPost,
      embedExternals: [{tag: "app.bsky.draft.defs#draftEmbedExternal", uri: link.uri}],
    }
  | _ => draftPost
  }
}

let composerStateToDraft = async (clients, state: Composer.state): result => {
  let localRefPaths = Map.make()
  let posts = await Promise.all(
    state.thread.posts->Array.map(post => postDraftToServerPost(clients, post, localRefPaths)),
  )
  let draft: Wire.t = {
    tag: "app.bsky.draft.defs#draft",
    deviceId: Identifiers.getDeviceId(),
    deviceName: DeviceName.getDeviceName()->String.slice(~start=0, ~end=100),
    posts,
    threadgateAllow: ?ThreadgatePolicy.threadgateAllowUISettingToAllowRecordValue(
      state.thread.threadgate,
    ),
    postgateEmbeddingRules: ?{
      switch Composer.postgateEmbeddingRules(state.thread.postgate) {
      | Nullable.Value(rules) if rules->Array.length > 0 => Some(rules)
      | _ => None
      }
    },
  }
  {draft, localRefPaths}
}
