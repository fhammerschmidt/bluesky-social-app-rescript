type options = {
  video: MediaVideoTypes.compressedVideo,
  client: RescriptAtproto.Client.t,
  dispatchUrl: Bindings.Url.input,
  setProgress: float => unit,
  signal: Bindings.Abort.signal,
  i18n: Bindings.Lingui.i18n,
}

let uploadVideo = async (options: options) => {
  let video = options.video
  let client = options.client
  let dispatchUrl = options.dispatchUrl
  let setProgress = options.setProgress
  let signal = options.signal
  let i18n = options.i18n
  MultipartRecovery.throwIfAborted(signal)
  await VideoUploadShared.getVideoUploadLimits(client, i18n)
  await MultipartUpload.uploadVideoMultipart({video, client, dispatchUrl, setProgress, signal})
}
