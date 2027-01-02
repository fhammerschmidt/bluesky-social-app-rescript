module Wire = RescriptAtproto.DraftWire
module DraftState = ComposerDraftTypes

type restoredCaption = {lang: string, content: string}

type restoredVideo = {
  uri: string,
  altText: string,
  mimeType: string,
  localRefPath: string,
  captions: array<restoredCaption>,
}

type result = {posts: array<DraftState.post>, restoredVideos: Map.t<int, restoredVideo>}

// Restored drafts use the historic wire field order, while fresh composer posts use their own.
type restoredEmbed = {
  quote: Nullable.t<DraftState.link>,
  link: Nullable.t<DraftState.link>,
  media: Nullable.t<DraftState.media>,
}

type imageSource = {id: string, path: string, width: float, height: float, mime: string}
type imageLog = {localRefPath: string, loadedPath: string, width: float, height: float}
type dimensionFailure = {path: string, error: JsPromise.reason}

type videoLog = {
  localRefPath: string,
  videoUri: string,
  altText: option<string>,
  mimeType: string,
  captionCount: int,
}

let altText = alt => alt->Option.filter(JsValue.isTruthy)->Option.getOr("")

// video:mime/type:id, or the older video:id form.
let parseVideoMimeType = localRefPath => {
  let parts = localRefPath->String.split(":")
  switch parts[1] {
  | Some(mime) if parts->Array.length >= 3 && mime->String.includes("/") => mime
  | _ => "video/mp4"
  }
}

let restoreImage = (image: Wire.image, loadedMedia) =>
  switch loadedMedia->Map.get(image.localRef.path) {
  | Some(path) if JsValue.isTruthy(path) =>
    let finish = ({width, height}: MediaUtil.dimensions) => {
      DraftLogger.logger.debug(
        "restoring image with localRefPath",
        Some(({localRefPath: image.localRef.path, loadedPath: path, width, height}: imageLog)),
      )
      let source: imageSource = {id: Nanoid.nonSecure(), path, width, height, mime: "image/jpeg"}
      Null.make(
        (
          dict{
            "alt": JsValue.toUnknown(altText(image.alt)),
            "localRefPath": JsValue.toUnknown(image.localRef.path),
            "source": JsValue.toUnknown(source),
          }: MediaImageTypes.composerImage
        ),
      )
    }
    let failure = error => {
      DraftLogger.logger.warn(
        "Failed to get image dimensions",
        Some(({path, error}: dimensionFailure)),
      )
      finish({width: 0., height: 0.})
    }
    // A native Promise continuation preserves the raw error and keeps the
    // image creation outside the dimensions catch, just like the original.
    switch NativeControl.tryCatchSync(() => Ok(Manip.getImageDim(path)), error => Error(error)) {
    | Ok(pending) => pending->JsPromise.thenMapWithRejection(finish, failure)
    | Error(error) => Promise.resolve(failure(error))
    }
  | _ => Promise.resolve(Null.null)
  }

let restoreImages = async (images, loadedMedia) => {
  let restored = await Promise.all(images->Array.map(image => restoreImage(image, loadedMedia)))
  restored->Array.filterMap(Null.toOption)
}

let restoreGif = (gifData: DraftTypes.gif) => {
  let media: GifPickerTypes.mediaObject = {
    url: gifData.url,
    dims: (gifData.width, gifData.height),
    duration: 0.,
    size: 0.,
  }
  DraftState.Gif({
    gif: {
      id: "",
      created: 0.,
      hasaudio: false,
      hascaption: false,
      flags: "",
      tags: [],
      title: "",
      content_description: gifData.alt,
      itemurl: "",
      url: gifData.url,
      media_formats: {gif: media, tinygif: media, preview: media},
    },
    alt: gifData.alt,
  })
}

let restoreVideo = (video: Wire.video, loadedMedia, index, restoredVideos) =>
  switch loadedMedia->Map.get(video.localRef.path) {
  | Some(videoUri) if JsValue.isTruthy(videoUri) =>
    let mimeType = parseVideoMimeType(video.localRef.path)
    let captions = video.captions->Option.filter(JsValue.isTruthy)->Option.getOr([])
    DraftLogger.logger.debug(
      "found video to restore",
      Some(
        (
          {
            localRefPath: video.localRef.path,
            videoUri,
            altText: video.alt,
            mimeType,
            captionCount: captions->Array.length,
          }: videoLog
        ),
      ),
    )
    restoredVideos->Map.set(
      index,
      {
        uri: videoUri,
        altText: altText(video.alt),
        mimeType,
        localRefPath: video.localRef.path,
        captions: captions->Array.map((c): restoredCaption => {lang: c.lang, content: c.content}),
      },
    )
  | _ => ()
  }

let first = values => values->Option.filter(JsValue.isTruthy)->Option.flatMap(values => values[0])

let restorePost = async (post: Wire.post, index, loadedMedia, restoredVideos): DraftState.post => {
  let richtext = SdkRichText.makeText({text: JsValue.isTruthy(post.text) ? post.text : ""})
  SdkRichText.detectFacetsWithoutResolution(richtext)

  // Choose the media variant by restored image count, not the server slot.
  let images = []
  switch post.embedImages {
  | Some(legacy) if JsValue.isTruthy(legacy) && legacy->Array.length > 0 =>
    images->Array.pushMany(await restoreImages(legacy, loadedMedia))
  | _ => ()
  }
  switch post.embedGallery {
  | Some(gallery) if JsValue.isTruthy(gallery) && gallery.items->Array.length > 0 =>
    let galleryImages = gallery.items->Array.filterMap(Wire.galleryImage)
    images->Array.pushMany(await restoreImages(galleryImages, loadedMedia))
  | _ => ()
  }

  let imageMedia = switch images->Array.length {
  | 0 => None
  | count if count <= Composer.legacyImagesEmbedMax => Some(DraftState.Images({images: images}))
  | _ => Some(DraftState.Gallery({images: images}))
  }
  let externals = post.embedExternals->Option.filter(JsValue.isTruthy)->Option.getOr([])
  // The first recognized GIF replaces restored images.
  let media = switch externals->Array.findMap(ext => DraftDisplay.parseGifFromUrl(ext.Wire.uri)) {
  | Some(gifData) => Some(restoreGif(gifData))
  | None => imageMedia
  }

  // Videos must be restored by reprocessing, rather than installing an embed.
  post.embedVideos
  ->first
  ->Option.forEach(video => restoreVideo(video, loadedMedia, index, restoredVideos))

  let quote =
    post.embedRecords
    ->first
    ->Option.map(record => {
      let uri = RescriptAtproto.AtUri.make(record.Wire.record.uri)
      let host = RescriptAtproto.AtUri.host(uri)
      let rkey = RescriptAtproto.AtUri.rkey(uri)
      ({kind: #link, uri: `https://bsky.app/profile/${host}/post/${rkey}`}: DraftState.link)
    })
  let link = switch media {
  | Some(_) => None
  | None =>
    externals
    ->Array.find(ext => DraftDisplay.parseGifFromUrl(ext.Wire.uri)->Option.isNone)
    ->Option.map((ext): DraftState.link => {kind: #link, uri: ext.uri})
  }
  let labels = []
  switch post.labels {
  | Some(raw) if JsValue.isTruthy(raw) && JsObject.hasProperty(raw, "values") =>
    for label of Wire.labelValues(raw)->Array.asIterable {
      labels->Array.push(label.Wire.value)->ignore
    }
  | _ => ()
  }

  {
    id: `draft-post-${index->Int.toString}`,
    richtext,
    topic: ?post.topic,
    shortenedGraphemeLength: richtext->RichTextManip.shortenLinks->SdkRichText.graphemeLength,
    labels,
    embed: (
      (
        {
          quote: quote->Nullable.fromOption,
          link: link->Nullable.fromOption,
          media: media->Nullable.fromOption,
        }: restoredEmbed
      ) :> DraftState.embed
    ),
  }
}

let draftToComposerPosts = async (draft: Wire.t, loadedMedia): result => {
  let restoredVideos = Map.make()
  let posts = await Promise.all(
    draft.posts->Array.mapWithIndex((post, index) =>
      restorePost(post, index, loadedMedia, restoredVideos)
    ),
  )
  {posts, restoredVideos}
}
