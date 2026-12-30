module Wire = RescriptAtproto.DraftWire

type refMetadata = {count: int, refs: array<string>}
type emptyMetric = {}

let parseGifFromUrl = uri =>
  try {
    let url = Url.make(uri)
    let hostname = Url.hostname(url)
    if hostname !== "media.tenor.com" && hostname !== "static.klipy.com" {
      None
    } else {
      let params = Url.searchParams(url)
      let read = key => Url.get(params, key)->Null.toOption->Option.getOr("")
      let height = JsString.parseIntRadix(read("hh"), 10)
      let width = JsString.parseIntRadix(read("ww"), 10)
      let alt = read("alt")
      if !JsValue.isTruthy(height) || !JsValue.isTruthy(width) {
        None
      } else {
        for key of Array.asIterable(["ww", "hh", "alt", "mp4", "webm"]) {
          Url.delete(params, key)
        }
        Some(({url: Url.toString(url), width, height, alt}: DraftTypes.gif))
      }
    }
  } catch {
  | _ => None
  }

type input = {view: Wire.view, analytics: Analytics.baseContext}

let draftViewToSummary = ({view, analytics}: input): DraftTypes.summary => {
  let isOriginatingDevice = view.draft.deviceId === Identifiers.getDeviceId()
  let postCount = view.draft.posts->Array.length
  let mediaCount = ref(0)
  let quoteCount = ref(0)
  let missingMedia = ref(false)
  let local = (localRef: Wire.localRef, alt): DraftTypes.localMedia => {
    mediaCount.contents = mediaCount.contents + 1
    let exists = DraftMediaStorage.mediaExists(localRef.path)
    if !exists {
      missingMedia.contents = true
    }
    {
      localPath: localRef.path,
      altText: alt->Option.filter(JsValue.isTruthy)->Option.getOr(""),
      exists,
    }
  }
  let posts = view.draft.posts->Array.mapWithIndex((post, index): DraftTypes.post => {
    let images = []
    for image of post.embedImages
    ->Option.filter(JsValue.isTruthy)
    ->Option.getOr([])
    ->Array.asIterable {
      images->Array.push(local(image.localRef, image.alt))->ignore
    }
    post.embedGallery
    ->Option.filter(JsValue.isTruthy)
    ->Option.forEach(gallery => {
      for item of gallery.items->Array.asIterable {
        switch Wire.galleryImage(item) {
        | Some(image) => images->Array.push(local(image.localRef, image.alt))->ignore
        | None => ()
        }
      }
    })
    let videos = []
    for video of post.embedVideos
    ->Option.filter(JsValue.isTruthy)
    ->Option.getOr([])
    ->Array.asIterable {
      videos->Array.push(local(video.localRef, video.alt))->ignore
    }
    let gif = ref(None)
    for externalEmbed of post.embedExternals
    ->Option.filter(JsValue.isTruthy)
    ->Option.getOr([])
    ->Array.asIterable {
      switch parseGifFromUrl(externalEmbed.uri) {
      | Some(data) =>
        mediaCount.contents = mediaCount.contents + 1
        gif.contents = Some(data)
      | None => ()
      }
    }
    quoteCount.contents =
      quoteCount.contents +
      post.embedRecords->Option.filter(JsValue.isTruthy)->Option.mapOr(0, Array.length)
    {
      id: `post-${Int.toString(index)}`,
      text: JsValue.isTruthy(post.text) ? post.text : "",
      images: ?{images->Array.length > 0 ? Some(images) : None},
      video: ?videos[0],
      gif: ?gif.contents,
    }
  })
  let meta: DraftTypes.meta = {
    isOriginatingDevice,
    postCount,
    replyCount: Int.toFloat(postCount - 1),
    hasMedia: mediaCount.contents > 0,
    hasMissingMedia: missingMedia.contents,
    mediaCount: mediaCount.contents,
    hasQuotes: quoteCount.contents > 0,
    quoteCount: quoteCount.contents,
  }
  if isOriginatingDevice && missingMedia.contents {
    analytics.logger.warn("Draft is missing media on originating device", Some(({}: emptyMetric)))
  }
  {
    id: view.id,
    createdAt: view.createdAt,
    updatedAt: view.updatedAt,
    draft: view.draft,
    posts,
    meta,
  }
}

let extractLocalRefs = (draft: Wire.t) => {
  let refs = Set.make()
  for post of draft.posts->Array.asIterable {
    for image of post.embedImages
    ->Option.filter(JsValue.isTruthy)
    ->Option.getOr([])
    ->Array.asIterable {
      refs->Set.add(image.localRef.path)
    }
    post.embedGallery
    ->Option.filter(JsValue.isTruthy)
    ->Option.forEach(gallery => {
      for item of gallery.items->Array.asIterable {
        switch item {
        | Nullable.Value(item) if Wire.isGalleryImage(item) =>
          refs->Set.add(Wire.galleryLocalRef(item).path)
        | _ => ()
        }
      }
    })
    for video of post.embedVideos
    ->Option.filter(JsValue.isTruthy)
    ->Option.getOr([])
    ->Array.asIterable {
      refs->Set.add(video.localRef.path)
    }
  }
  DraftLogger.logger.debug(
    "extracted localRefs from draft",
    Some(
      (
        {
          count: refs->Set.size,
          refs: refs->Set.values->IteratorObject.asIterable->Array.fromIterable,
        }: refMetadata
      ),
    ),
  )
  refs
}

let threadgateToUISettings = rules =>
  rules
  ->Option.filter(JsValue.isTruthy)
  ->Option.getOr([])
  ->Array.filterMap(rule =>
    if JsObject.hasProperty(rule, "$type") {
      switch Wire.ruleTag(rule) {
      | "app.bsky.feed.threadgate#mentionRule" => Some(ThreadgateTypes.Mention({}))
      | "app.bsky.feed.threadgate#followingRule" => Some(Following({}))
      | "app.bsky.feed.threadgate#followerRule" => Some(Followers({}))
      | "app.bsky.feed.threadgate#listRule" if JsObject.hasProperty(rule, "list") =>
        Some(List({list: Wire.ruleList(rule)}))
      | _ => None
      }
    } else {
      None
    }
  )
