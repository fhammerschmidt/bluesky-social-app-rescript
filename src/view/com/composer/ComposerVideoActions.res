type dispatch = ComposerDraftTypes.action => unknown
type metricSource = ComposerVideoPreparation.metricSource
type translate = Lingui.descriptor => string

type restoreContext = {
  postId: string,
  video: DraftRestore.restoredVideo,
  analytics: metricSource,
  dispatch: dispatch,
  pdsClient: RescriptAtproto.Client.t,
  dispatchUrl: string,
  i18n: Lingui.i18n,
}

type restoreLog = {postId: string, videoUri: string, altText: string, captionCount: int}
type copiedLog = {source: string, temp: string}
type errorLog = {postId: string, error: JsPromise.reason}
type safeMessageLog = {safeMessage: JsPromise.reason}

// Share-extension URIs may omit duration. Native GIFs must skip the probe:
// they have no video track and the iOS probe would never settle.
// Native catch retains the original probe rejection and keeps the existing
// selected asset on failure, including when merging probe properties fails.
let probeAsset = NativeControl.createPreparedAwaitRecovery(
  asset => asset,
  _ => None,
  (_, _) => (),
  asset =>
    ComposerVideoMetadata.fromUri(ExpoImagePicker.uri(asset), ExpoImagePicker.mimeType(asset)),
  ComposerVideoPreparation.mergeProbe,
  (asset, error) => {
    Logger.logger.warn(
      "selectVideo: duration probe failed",
      Some(({safeMessage: error}: safeMessageLog)),
    )
    asset
  },
)

let useSelectVideo = (
  translate: translate,
  i18n,
  pdsClient,
  dispatchUrl,
  dispatch,
  analytics: metricSource,
) => React.useCallback6(async (postId, asset) => {
    let asset = if ComposerVideoPreparation.needsProbe(asset) {
      await probeAsset(asset)
    } else {
      asset
    }
    ComposerVideoPreparation.startSelected(
      asset,
      postId,
      analytics,
      dispatch,
      pdsClient,
      dispatchUrl,
      i18n,
    )
  }, (translate, i18n, pdsClient, dispatchUrl, dispatch, analytics.metric))

let loadRestoredAsset = async (context: restoreContext) => {
  let video = context.video
  Logger.logger.debug(
    "restoring video from draft",
    Some(
      (
        {
          postId: context.postId,
          videoUri: video.uri,
          altText: video.altText,
          captionCount: video.captions->Array.length,
        }: restoreLog
      ),
    ),
  )
  if AppEnv.isWeb {
    let response = await Fetch.fetchUrl(video.uri)
    let blob = await Fetch.blob(response)
    let file = BrowserMedia.fileFromBlobs([blob], "restored-video", {mime: video.mimeType})
    await ComposerVideoMetadata.fromFile(file)
  } else {
    let uri = if AppEnv.isAndroid {
      // The native probe needs an unescaped filename on Android.
      let source = ExpoFileSystem.make(video.uri)
      let now = Date.now()->JsValue.toString
      let extension = VideoUtil.mimeToExt(video.mimeType)
      let temp = ExpoFileSystem.makeChildFile(
        ExpoFileSystem.cache,
        `draft-video-${now}.${extension}`,
      )
      await ExpoFileSystem.copy(source, temp)
      Logger.logger.debug(
        "restoreVideo: copied to temp file",
        Some(({source: video.uri, temp: ExpoFileSystem.uri(temp)}: copiedLog)),
      )
      ExpoFileSystem.uri(temp)
    } else {
      video.uri
    }
    await ComposerVideoMetadata.fromUri(uri, Nullable.make(video.mimeType))
  }
}

let restore = NativeControl.createPreparedAwaitRecovery(
  context => context,
  _ => None,
  (_, _) => (),
  loadRestoredAsset,
  (context, asset) =>
    ComposerVideoPreparation.startRestored(
      asset,
      context.postId,
      context.video,
      context.analytics,
      context.dispatch,
      context.pdsClient,
      context.dispatchUrl,
      context.i18n,
    ),
  (context, error) =>
    Logger.logger.error(
      LoggerTypes.Text("Failed to restore video from draft"),
      Some(({postId: context.postId, error}: errorLog)),
    ),
)

let useRestoreVideo = (
  translate: translate,
  i18n,
  pdsClient,
  dispatchUrl,
  dispatch,
  analytics: metricSource,
) =>
  React.useCallback6(
    (postId, video) => restore({postId, video, analytics, dispatch, pdsClient, dispatchUrl, i18n}),
    (translate, i18n, pdsClient, dispatchUrl, dispatch, analytics.metric),
  )
