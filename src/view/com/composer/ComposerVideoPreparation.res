module T = ComposerDraftTypes
module V = Bindings.JsValue
module Picker = Bindings.ExpoImagePicker
module Abort = Bindings.Abort
module Lingui = Bindings.Lingui
module Video = ComposerVideoTypes

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/lib/constants") external maxDuration: float = "VIDEO_MAX_DURATION_MS"

let needsProbe = asset =>
  switch asset->Picker.duration {
  | Nullable.Value(_) => false
  | _ =>
    isNative &&
    switch asset->Picker.mimeType {
    | Nullable.Value(mimeType) => mimeType != "image/gif"
    | _ => true
    }
  }

let prefer = (primary, fallback) =>
  switch primary {
  | Nullable.Value(_) => primary
  | _ => fallback()
  }

// Native open-object spread retains all picker fields, including symbols and
// browser File, and evaluates the override expressions after the spread.
let mergeProbe = (asset, probed) =>
  dict{
    ...asset,
    "mimeType": V.toUnknown(prefer(probed->Picker.mimeType, () => asset->Picker.mimeType)),
    "width": V.toUnknown(prefer(probed->Picker.nullableWidth, () => asset->Picker.nullableWidth)),
    "height": V.toUnknown(
      prefer(probed->Picker.nullableHeight, () => asset->Picker.nullableHeight),
    ),
    "duration": V.toUnknown(probed->Picker.duration),
  }

type metricSource = {metric: 'a. (VideoTelemetry.event, 'a) => unit}
type client
type prepared = {abortController: Abort.controller, telemetry: VideoTelemetry.telemetry}

@module("./state/video")
external processVideo: (
  Picker.asset,
  Video.action => unit,
  client,
  string,
  Abort.signal,
  Lingui.i18n,
  VideoTelemetry.telemetry,
) => promise<unit> = "processVideo"

let dispatchVideoAction = (composerDispatch, postId, videoAction) =>
  composerDispatch(
    T.UpdatePost({postId, postAction: EmbedUpdateVideo({videoAction: videoAction})}),
  )->ignore

let prepare = (asset, postId, ax: metricSource, composerDispatch, i18n) => {
  let abortController = Abort.make()
  let telemetry = VideoTelemetry.createVideoTelemetry({
    asset,
    signal: abortController->Abort.signal,
    metric: ax.metric,
  })
  telemetry.picked()
  composerDispatch(
    T.UpdatePost({
      postId,
      postAction: EmbedAddVideo({asset, abortController, telemetry}),
    }),
  )->ignore
  if (
    switch asset->Picker.duration {
    | Nullable.Value(_) => asset->Picker.requiredDuration > maxDuration
    | _ => false
    }
  ) {
    dispatchVideoAction(
      composerDispatch,
      postId,
      Video.ToError({
        error: i18n->Lingui.translate(Lingui.msg({message: "Videos must be 10 minutes or less."})),
        signal: abortController->Abort.signal,
      }),
    )
    None
  } else {
    Some({abortController, telemetry})
  }
}

let start = (asset, postId, composerDispatch, pdsClient, dispatchUrl, i18n, prepared) =>
  processVideo(
    asset,
    videoAction => dispatchVideoAction(composerDispatch, postId, videoAction),
    pdsClient,
    dispatchUrl,
    prepared.abortController->Abort.signal,
    i18n,
    prepared.telemetry,
  )->ignore

let startSelected = (asset, postId, ax, composerDispatch, pdsClient, dispatchUrl, i18n) =>
  switch prepare(asset, postId, ax, composerDispatch, i18n) {
  | Some(prepared) => start(asset, postId, composerDispatch, pdsClient, dispatchUrl, i18n, prepared)
  | None => ()
  }

let startRestored = (
  asset,
  postId,
  videoInfo: ComposerSession.restoredVideo,
  ax,
  composerDispatch,
  pdsClient,
  dispatchUrl,
  i18n,
) =>
  switch prepare(asset, postId, ax, composerDispatch, i18n) {
  | Some(prepared) =>
    if V.isTruthy(videoInfo.altText) {
      dispatchVideoAction(
        composerDispatch,
        postId,
        Video.UpdateAltText({
          altText: videoInfo.altText,
          signal: prepared.abortController->Abort.signal,
        }),
      )
    }
    if isWeb && videoInfo.captions->Array.length > 0 {
      let captionTracks = videoInfo.captions->Array.map(c => {
        Video.lang: c.lang,
        file: Bindings.BrowserMedia.fileFromText(
          [c.content],
          "caption-" ++ c.lang ++ ".vtt",
          {mime: "text/vtt"},
        ),
      })
      dispatchVideoAction(
        composerDispatch,
        postId,
        Video.UpdateCaptions({
          updater: _ => captionTracks,
          signal: prepared.abortController->Abort.signal,
        }),
      )
    }
    start(asset, postId, composerDispatch, pdsClient, dispatchUrl, i18n, prepared)
  | None => ()
  }
