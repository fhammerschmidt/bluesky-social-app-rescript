module Wire = RescriptAtproto.PostWire
module Client = RescriptAtproto.Client

type context = {
  appviewClient: Client.t,
  chatClient: Client.t,
  pdsClient: Client.t,
  queryClient: ReactQuery.client,
  onStateChange: option<string => unit>,
}

@module("#/lib/constants")
external postImageSize: MediaImageTypes.compressionOptions = "IMAGE_SIZE_CONFIG_POSTS"

let resolveRT = async (appviewClient, richtext) => {
  let trimmedText =
    SdkRichText.text(richtext)->String.replaceRegExp(/^(\s*\n)+/, "")->String.trimEnd
  let rt = SdkRichText.makeTextWithOptions({text: trimmedText}, {cleanNewlines: true})
  let _ = await SdkRichText.detectFacets(rt, appviewClient)
  rt->RichTextManip.shortenLinks->RichTextManip.stripInvalidMentions
}

let clients = context => {
  ResolveLink.appviewClient: context.appviewClient,
  chatClient: context.chatClient,
}

let state = (context, message) =>
  context.onStateChange->Option.forEach(callback => callback(message()))

let startThumbnailUpload = (context, thumb) =>
  switch thumb {
  | Some(image) if JsValue.isTruthy(image) =>
    state(context, () => Lingui.t`Uploading link thumbnail...`)
    let {path, mime} = MediaImageTypes.source(image)
    Some(UploadBlob.uploadBlob(context.pdsClient, Uri(path), mime->Nullable.toOption))
  | _ => None
  }

let uploadImages = (context, images, makeImage) => {
  Logger.logger.debug("Uploading images", Some({"count": images->Array.length}))
  state(context, () => Lingui.t`Uploading images...`)
  Promise.all(
    images->Array.mapWithIndex(async (image, i) => {
      Logger.logger.debug(`Compressing image #${Int.toString(i)}`, None)
      let {path, width, height, mime} = await Compress.compressImage(image, postImageSize)
      Logger.logger.debug(`Uploading image #${Int.toString(i)}`, None)
      let {blob} = await UploadBlob.uploadBlob(context.pdsClient, Uri(path), Some(mime))
      makeImage(blob, MediaImageTypes.alt(image), ({width, height}: Wire.aspectRatio))
    }),
  )
}

let addCreator = (data: Wire.externalData, authorDid) =>
  switch authorDid {
  | Some(did) if RescriptAtproto.Identifiers.isValidDid(did) => {...data, creator: did}
  | _ => data
  }

let resolveMedia = async (context, embedDraft: ComposerDraftTypes.embed): option<Wire.media> =>
  switch embedDraft.media {
  | Nullable.Value(ComposerDraftTypes.Images({images})) =>
    Some(
      Wire.Images({
        images: await uploadImages(context, images, (image, alt, aspectRatio): Wire.image => {
          Wire.image,
          alt,
          aspectRatio,
        }),
      }),
    )
  | Nullable.Value(Gallery({images})) =>
    Some(
      Wire.Gallery({
        items: await uploadImages(context, images, (image, alt, aspectRatio): Wire.galleryImage => {
          Wire.tag: #"app.bsky.embed.gallery#image",
          image,
          alt,
          aspectRatio,
        }),
      }),
    )
  | Nullable.Value(Video({
      video: ComposerVideoTypes.Done({asset, video, pendingPublish, altText, captions, _}),
    })) =>
    let captions = await Promise.all(
      captions
      ->Array.filter(caption => caption.lang !== "")
      ->Array.map(async caption => {
        let response = await Client.uploadBlob(
          context.pdsClient,
          caption.file,
          {encoding: Some("text/vtt")},
        )
        ({Wire.lang: caption.lang, file: response.body.blob}: Wire.caption)
      }),
    )
    let width = Math.round(ExpoImagePicker.width(asset))
    let height = Math.round(ExpoImagePicker.height(asset))
    let aspectRatio = if width > 0. && height > 0. {
      Some(({width, height}: Wire.aspectRatio))
    } else {
      Logger.logger.error(
        LoggerTypes.Text(
          `Invalid aspect ratio - got { width: ${JsValue.toString(
              ExpoImagePicker.width(asset),
            )}, height: ${JsValue.toString(ExpoImagePicker.height(asset))} }`,
        ),
        None,
      )
      None
    }
    Some(
      Wire.Video({
        video: pendingPublish.blobRef,
        alt: altText !== "" ? Some(altText) : None,
        captions: captions->Array.length == 0 ? None : Some(captions),
        aspectRatio,
        presentation: video.mimeType === "image/gif" ? #gif : #default,
      }),
    )
  | Nullable.Value(Gif({gif, alt})) =>
    let resolved = await ResolveLink.fetchResolveGifQuery(context.queryClient, gif)
    let thumb = switch startThumbnailUpload(context, resolved.thumb) {
    | Some(pending) => Some((await pending).blob)
    | None => None
    }
    Some(
      Wire.External({
        data: {
          uri: resolved.uri,
          title: resolved.title,
          description: GifDescription.createGIFDescription(resolved.title, Some(alt)),
          ?thumb,
        },
      }),
    )
  | _ =>
    switch embedDraft.link {
    | Nullable.Value(link) if JsValue.isTruthy(link) =>
      let resolved = await ResolveLink.fetchResolveLinkQuery(
        context.queryClient,
        clients(context),
        link.uri,
      )
      switch resolved.tag {
      | #"external" =>
        let thumb = switch startThumbnailUpload(context, ResolveApiTypes.resultThumb(resolved)) {
        | Some(pending) => Some((await pending).blob)
        | None => None
        }
        let data: Wire.externalData = {
          uri: ResolveApiTypes.resultUri(resolved),
          title: ResolveApiTypes.resultTitle(resolved),
          description: ResolveApiTypes.resultDescription(resolved),
          ?thumb,
          associatedRefs: ?ResolveApiTypes.resultAssociatedRefs(resolved),
        }
        Some(Wire.External({data: addCreator(data, ResolveApiTypes.resultAuthorDid(resolved))}))
      | #"chat-invite" =>
        switch LexiconBindings.asType(
          DmLexicon.joinLinkPreview,
          ResolveApiTypes.resultView(resolved),
        ) {
        | Nullable.Value(view) =>
          Some(
            Wire.External({
              data: {
                uri: ResolveApiTypes.resultUri(resolved),
                title: view.name,
                description: `${JsValue.toString(view.memberCount)}/${JsValue.toString(
                    view.memberLimit,
                  )}`,
              },
            }),
          )
        | _ => None
        }
      | #record => None
      }
    | _ => None
    }
  }

let resolveRecord = async (context, uri): Wire.strongRef => {
  let resolved = await ResolveLink.fetchResolveLinkQuery(context.queryClient, clients(context), uri)
  if resolved.tag !== #record {
    JsError.throwWithMessage(Lingui.t`Expected uri to resolve to a record`)
  }
  let record = ResolveApiTypes.resolvedRecord(resolved)
  (record :> Wire.strongRef)
}

let resolveEmbed = async (context, draft: ComposerDraftTypes.post): option<Wire.embed> =>
  switch draft.embed.quote {
  | Nullable.Value(quote) if JsValue.isTruthy(quote) =>
    let (media, record) = await Promise.all2((
      resolveMedia(context, draft.embed),
      resolveRecord(context, quote.uri),
    ))
    switch media {
    | Some(media) =>
      Some(Wire.RecordWithMedia({record: {tag: #"app.bsky.embed.record", record}, media}))
    | None => Some(Wire.Record({record: record}))
    }
  | _ =>
    let media = await resolveMedia(context, draft.embed)
    switch media {
    | Some(media) => Some(media :> Wire.embed)
    | None =>
      switch draft.embed.link {
      | Nullable.Value(link) if JsValue.isTruthy(link) =>
        let resolved = await ResolveLink.fetchResolveLinkQuery(
          context.queryClient,
          clients(context),
          link.uri,
        )
        if resolved.tag == #record {
          Some(Wire.Record({record: (ResolveApiTypes.resolvedRecord(resolved) :> Wire.strongRef)}))
        } else {
          None
        }
      | _ => None
      }
    }
  }
