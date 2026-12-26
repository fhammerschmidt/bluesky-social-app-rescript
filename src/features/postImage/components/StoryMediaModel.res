type colors = {
  background: string,
  text: string,
  muted: string,
  hairline: string,
  link: string,
  outline: string,
}

type dimensions = {width: float, height: float}

type photo = {
  thumb: string,
  fullsize: string,
  alt: string,
  aspectRatio: Nullable.t<dimensions>,
}

@get external images: LexiconBindings.imagesMedia => array<photo> = "images"
@get external fullsize: LexiconBindings.mediaItem => string = "fullsize"
@get external aspectRatio: LexiconBindings.mediaItem => Nullable.t<dimensions> = "aspectRatio"
@get external videoAspect: LexiconBindings.viewEmbed => Nullable.t<dimensions> = "aspectRatio"
@get external videoThumb: LexiconBindings.viewEmbed => Nullable.t<string> = "thumbnail"
@get external videoPresentation: LexiconBindings.viewEmbed => Nullable.t<string> = "presentation"
@get external externalLink: LexiconBindings.shareExternalView => PostEmbedUi.link = "external"
@get external linkThumb: PostEmbedUi.link => Nullable.t<string> = "thumb"

// Keep the full-size image and all other original own fields, but do not
// draw an ALT badge on the exported picture.
let getStoryPhotos = embed => {
  let photos = switch LexiconBindings.asType(LexiconBindings.imagesView, embed) {
  | Nullable.Value(view) => Nullable.make(images(view))
  | _ =>
    switch LexiconBindings.asType(LexiconBindings.galleryView, embed) {
    | Nullable.Value(view) =>
      Nullable.make(
        view.items
        ->JsArray.filter(item => LexiconBindings.isType(LexiconBindings.galleryViewImage, item))
        ->JsArray.map(item => {
          thumb: fullsize(item),
          fullsize: fullsize(item),
          alt: "",
          aspectRatio: aspectRatio(item),
        }),
      )
    | _ => Nullable.undefined
    }
  }
  switch photos {
  | Nullable.Value(photos) if JsValue.isTruthy(JsArray.rawLength(photos)) =>
    Nullable.make(
      photos
      ->JsArray.slice(0.0, 4.0)
      ->JsArray.map(img => JsObject.copyWithOverrides(img, {"alt": "", "thumb": img.fullsize})),
    )
  | _ => Nullable.undefined
  }
}

type quoted = {
  author: ProfileModeration.view,
  richText: SdkRichText.t,
  numbering: Const.numbering,
  view: RescriptAtproto.PostView.t,
}

type unavailable = [#deleted | #blocked | #removed]
type embedResult = {media?: unknown, quoted?: quoted, unavailable?: unavailable}

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external notFound: LexiconBindings.schema<unknown> = "viewNotFound"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external blocked: LexiconBindings.schema<unknown> = "viewBlocked"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external detached: LexiconBindings.schema<unknown> = "viewDetached"

let getUnavailableQuote = embed => {
  let record = switch LexiconBindings.asType(LexiconBindings.quoteEnvelope, embed) {
  | Nullable.Value(view) => view.record
  | _ =>
    switch LexiconBindings.asType(LexiconBindings.quoteWithMedia, embed) {
    | Nullable.Value(view) => view.record.record
    | _ => JsValue.toUnknown(None)
    }
  }
  if LexiconBindings.isType(notFound, record) {
    Nullable.make(#deleted)
  } else if LexiconBindings.isType(blocked, record) {
    Nullable.make(#blocked)
  } else if LexiconBindings.isType(detached, record) {
    Nullable.make(#removed)
  } else {
    Nullable.undefined
  }
}

@get external quoteIndex: LexiconBindings.quotedRecord => Nullable.t<float> = "opThreadPostIndex"
@get external quoteCount: LexiconBindings.quotedRecord => Nullable.t<float> = "opThreadPostCount"
@get external recordText: PostPresentationUi.postRecord => Nullable.t<string> = "text"

@obj
external withMediaResult: (
  ~media: unknown,
  ~quoted: Nullable.t<quoted>,
  ~unavailable: Nullable.t<unavailable>,
) => embedResult = ""

@obj external mediaOnly: (~media: unknown) => embedResult = ""
@obj external quotedOnly: (~quoted: quoted) => embedResult = ""
@obj external unavailableOnly: (~unavailable: unavailable) => embedResult = ""

// Split native media from the quote card (or unavailable-quote note) without
// rebuilding or closing open lexicon payloads.
let getStoryEmbed = (post): embedResult => {
  let embed = RescriptAtproto.PostView.embed(post)
  if !JsValue.isTruthy(embed) {
    {}
  } else {
    let unavailable = getUnavailableQuote(embed)
    let record = UseCanSharePostImage.getQuotedRecord(post)
    let view = UseCanSharePostImage.getQuotedPostView(post)
    let value = switch view {
    | Nullable.Value(view) => RescriptAtproto.PostView.record(view)
    | _ => JsValue.toUnknown(None)
    }
    let value = LexiconBindings.isType(PostPresentationUi.postSchema, value)
      ? PostPresentationUi.nullableRecord(Nullable.getUnsafe(view))
      : Nullable.undefined
    let quoted = if JsValue.isTruthy(record) && JsValue.isTruthy(view) {
      let record = Nullable.getUnsafe(record)
      let view = Nullable.getUnsafe(view)
      let author = PostModeration.author(view)
      let text = switch value {
      | Nullable.Value(value) => recordText(value)->Nullable.toOption->Option.getOr("")
      | _ => ""
      }
      let facets = switch value {
      | Nullable.Value(value) => value.facets
      | _ => None
      }
      Nullable.make({
        author,
        richText: SdkRichText.make({text, facets}),
        numbering: Const.makeNumbering(
          ~opThreadPostIndex=quoteIndex(record),
          ~opThreadPostCount=quoteCount(record),
        ),
        view,
      })
    } else {
      Nullable.undefined
    }
    switch LexiconBindings.asType(LexiconBindings.quoteWithMedia, embed) {
    | Nullable.Value(view) => withMediaResult(~media=view.media, ~quoted, ~unavailable)
    | _ =>
      if LexiconBindings.isType(LexiconBindings.quoteEnvelope, embed) {
        switch quoted {
        | Nullable.Value(quoted) => quotedOnly(~quoted)
        | _ =>
          switch unavailable {
          | Nullable.Value(unavailable) => unavailableOnly(~unavailable)
          | _ => mediaOnly(~media=embed)
          }
        }
      } else {
        mediaOnly(~media=embed)
      }
    }
  }
}

@get external mediaValue: embedResult => unknown = "media"
@get external quotedValue: embedResult => Nullable.t<quoted> = "quoted"

let getImageUrls = post => {
  let urls: array<string> = []
  let addAvatar = avatar => {
    if JsValue.isTruthy(avatar) {
      urls
      ->Array.push(MediaUtil.convertCdnPreset(Nullable.getUnsafe(avatar), #avatar_thumbnail))
      ->ignore
    }
  }
  let addMedia = embed =>
    switch getStoryPhotos(embed) {
    | Nullable.Value(photos) =>
      urls->JsArray.pushSpread(photos->JsArray.map(photo => photo.fullsize))->ignore
    | _ =>
      switch LexiconBindings.asType(LexiconBindings.videoView, embed) {
      | Nullable.Value(video) =>
        let thumbnail = videoThumb(video)
        if JsValue.isTruthy(thumbnail) {
          urls->Array.push(Nullable.getUnsafe(videoThumb(video)))->ignore
        }
      | _ =>
        switch LexiconBindings.asType(LexiconBindings.shareExternalView, embed) {
        | Nullable.Value(view) =>
          if JsValue.isTruthy(linkThumb(externalLink(view))) {
            urls->Array.push(Nullable.getUnsafe(linkThumb(externalLink(view))))->ignore
          }
        | _ => ()
        }
      }
    }
  addAvatar(ProfileModeration.avatar(PostModeration.author(post)))
  let result = getStoryEmbed(post)
  let media = mediaValue(result)
  let quoted = quotedValue(result)
  addMedia(media)
  // Quotes draw only their authors and text, not their own attached media.
  addAvatar(
    switch quoted {
    | Nullable.Value(quoted) => ProfileModeration.avatar(quoted.author)
    | _ => Nullable.undefined
    },
  )
  urls
}

let usePrefetchedImages = post => {
  let (isDone, setIsDone) = ReactState.useLazyBoolState(() =>
    JsArray.rawLength(getImageUrls(post)) === 0.0
  )
  React.useEffect1(() => {
    let urls = getImageUrls(post)
    if !JsValue.isTruthy(JsArray.rawLength(urls)) {
      None
    } else {
      let cancelled = ref(false)
      let done = () => {
        if !cancelled.contents {
          setIsDone(true)
        }
      }
      let timer = Timer.setTimeout(done, 8000.0)
      ExpoImage.prefetchWithPolicy(urls, #"memory-disk")->JsPromise.thenEither(done, done)->ignore
      Some(
        () => {
          cancelled.contents = true
          Timer.clearTimeout(timer)
        },
      )
    }
  }, [post])
  isDone
}

@get external unavailableValue: embedResult => Nullable.t<unavailable> = "unavailable"
