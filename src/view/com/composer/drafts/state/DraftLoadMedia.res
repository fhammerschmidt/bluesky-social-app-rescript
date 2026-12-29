module Wire = RescriptAtproto.DraftWire

type loadedMedia = {loadedMedia: Map.t<string, string>}
type mediaKind = Image | GalleryImage | Video
type mediaContext = {kind: mediaKind, path: string, loadedMedia: Map.t<string, string>}
type mediaFailure = {path: string, safeMessage: unknown}

// Native await/catch keeps the raw SDK/storage rejection. The legacy image
// and video messages read .message; gallery handles non-Error values too.
let loadLocalMedia = NativeControl.createPreparedAwaitRecovery(
  context => context,
  _ => None,
  (_, _) => (),
  (context: mediaContext) => DraftMediaStorage.loadMediaFromLocal(context.path),
  (context, url) => context.loadedMedia->Map.set(context.path, url),
  (context, error) => {
    let (message, safeMessage) = switch context.kind {
    | Image => ("Failed to load draft image", JsPromise.rawMessage(error))
    | GalleryImage => (
        "Failed to load draft gallery image",
        JsValue.toUnknown(JsPromise.errorMessage(error)),
      )
    | Video => ("Failed to load draft video", JsPromise.rawMessage(error))
    }
    DraftLogger.logger.error(
      LoggerTypes.Text(message),
      Some(({path: context.path, safeMessage}: mediaFailure)),
    )
  },
)

let loadDraftMedia = async (draft: Wire.t): loadedMedia => {
  let loadedMedia = Map.make()
  if JsValue.isTruthy(draft.deviceId) && draft.deviceId !== Identifiers.getDeviceId() {
    {loadedMedia: loadedMedia}
  } else {
    for post of draft.posts->Array.asIterable {
      for image of post.embedImages
      ->Option.filter(JsValue.isTruthy)
      ->Option.getOr([])
      ->Array.asIterable {
        await loadLocalMedia({kind: Image, path: image.localRef.path, loadedMedia})
      }
      switch post.embedGallery {
      | Some(gallery) if JsValue.isTruthy(gallery) =>
        for item of gallery.items->Array.asIterable {
          switch item {
          | Nullable.Value(item) if Wire.isGalleryImage(item) =>
            await loadLocalMedia({
              kind: GalleryImage,
              path: Wire.galleryLocalRef(item).path,
              loadedMedia,
            })
          | _ => ()
          }
        }
      | _ => ()
      }
      for video of post.embedVideos
      ->Option.filter(JsValue.isTruthy)
      ->Option.getOr([])
      ->Array.asIterable {
        await loadLocalMedia({kind: Video, path: video.localRef.path, loadedMedia})
      }
    }
    {loadedMedia: loadedMedia}
  }
}
