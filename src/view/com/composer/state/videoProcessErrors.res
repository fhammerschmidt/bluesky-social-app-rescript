module Lingui = Bindings.Lingui
module JsPromise = Bindings.JsPromise

@module("#/lib/strings/errors") external isNetworkError: JsPromise.reason => bool = "isNetworkError"
@module("#/lib/constants") external videoMaxSizeMb: float = "VIDEO_MAX_SIZE_MB"
let \"VIDEO_MAX_SIZE_MB" = videoMaxSizeMb

let validationError = (reason, i18n) =>
  switch reason->Nullable.toOption {
  | Some("video_too_long") =>
    Nullable.make(Lingui.translate(i18n, Lingui.msgTag`The selected video is too long.`))
  | Some("bad_aspect_ratio") =>
    Nullable.make(
      Lingui.translate(i18n, Lingui.msgTag`The selected video has an unsupported aspect ratio.`),
    )
  | Some("unsupported_codec") =>
    Nullable.make(
      Lingui.translate(i18n, Lingui.msgTag`The selected video uses an unsupported format.`),
    )
  | Some("encoded_video_too_large") =>
    Nullable.make(
      Lingui.translate(
        i18n,
        Lingui.msgTag`The processed video is too large. Please try again with a smaller file.`,
      ),
    )
  | _ => Nullable.undefined
  }

let getProcessingErrorMessage = (failureCode, reason, i18n) => {
  let validation = validationError(reason, i18n)
  if failureCode === Nullable.make("validation_failure") {
    switch validation {
    | Nullable.Value(message) => message
    | _ => Lingui.translate(i18n, Lingui.msgTag`The selected video could not be processed.`)
    }
  } else {
    // Support workers deployed before failureCode was added.
    switch validation {
    | Nullable.Value(message)
      if !Bindings.JsValue.isTruthy(failureCode) && Bindings.JsValue.isTruthy(message) => message
    | _ =>
      switch failureCode->Nullable.toOption {
      | Some("encoding_failure") =>
        Lingui.translate(i18n, Lingui.msgTag`The selected video could not be encoded.`)
      | Some("pds_upload_failure") =>
        Lingui.translate(
          i18n,
          Lingui.msgTag`The video could not be uploaded to your hosting provider. Please try again.`,
        )
      | Some("pds_upload_unsupported_blob_size") =>
        Lingui.translate(
          i18n,
          Lingui.msgTag`Your hosting provider does not support videos this large. Please try again with a smaller file.`,
        )
      | _ => Lingui.translate(i18n, Lingui.msgTag`Video failed to process`)
      }
    }
  }
}

let tooLarge = i18n =>
  Lingui.translate(
    i18n,
    Lingui.msgTag`The selected video is larger than ${Lingui.Number(
      \"VIDEO_MAX_SIZE_MB",
    )} MB. Please try again with a smaller file.`,
  )

let getCompressErrorMessage = (reason, i18n) =>
  switch VideoProcessTypes.classifyCompress(reason) {
  | VideoProcessTypes.Abort(_) => Null.null
  | TooLarge(_) => Null.make(tooLarge(i18n))
  | _ =>
    VideoProcessTypes.logger->VideoProcessTypes.logError(
      "Error compressing video",
      {safeMessage: reason},
    )
    Null.make(Lingui.translate(i18n, Lingui.msgTag`An error occurred while compressing the video.`))
  }

let uploadLimitMessage = (message, i18n) =>
  switch message {
  | "User is not allowed to upload videos" =>
    Some(Lingui.translate(i18n, Lingui.msgTag`You are not allowed to upload videos.`))
  | "Uploading is disabled at the moment" =>
    Some(
      Lingui.translate(
        i18n,
        Lingui.msgTag`Hold up! We’re gradually giving access to video, and you’re still waiting in line. Check back soon!`,
      ),
    )
  | "Failed to get user's upload stats" =>
    Some(
      Lingui.translate(
        i18n,
        Lingui.msgTag`We were unable to determine if you are allowed to upload videos. Please try again.`,
      ),
    )
  | "User has exceeded daily upload bytes limit" =>
    Some(
      Lingui.translate(
        i18n,
        Lingui.msgTag`You've reached your daily limit for video uploads (too many bytes)`,
      ),
    )
  | "User has exceeded daily upload videos limit" =>
    Some(
      Lingui.translate(
        i18n,
        Lingui.msgTag`You've reached your daily limit for video uploads (too many videos)`,
      ),
    )
  | "Account is not old enough to upload videos" =>
    Some(
      Lingui.translate(
        i18n,
        Lingui.msgTag`Your account is not yet old enough to upload videos. Please try again later.`,
      ),
    )
  | "file size (100000001 bytes) is larger than the maximum allowed size (100000000 bytes)"
  | "file size (300000001 bytes) is larger than the maximum allowed size (300000000 bytes)" =>
    Some(tooLarge(i18n))
  | "Confirm your email address to upload videos" =>
    Some(Lingui.translate(i18n, Lingui.msgTag`Please confirm your email address to upload videos.`))
  | _ => None
  }

let fallbackUploadMessage = (reason, i18n) => {
  if isNetworkError(reason) {
    Lingui.translate(
      i18n,
      Lingui.msgTag`An error occurred while uploading the video. Please check your internet connection and try again.`,
    )
  } else {
    // Only log errors if they are unknown (and not network errors).
    VideoProcessTypes.logger->VideoProcessTypes.logError(
      "Error uploading video",
      {safeMessage: reason},
    )
    let message = switch reason {
    | JsPromise.Error(error) => JsError.message(error)
    | _ => ""
    }
    Lingui.translate(
      i18n,
      Lingui.msgTag`An error occurred while uploading the video. ${Lingui.Text(message)}`,
    )
  }
}

let getUploadErrorMessage = (reason, i18n) =>
  switch VideoProcessTypes.classifyUpload(reason) {
  | VideoProcessTypes.Abort(_) => Null.null
  | Multipart(_) | Limit(_) =>
    switch uploadLimitMessage(VideoProcessTypes.errorMessage(reason), i18n) {
    | Some(message) => Null.make(message)
    | None => Null.make(fallbackUploadMessage(reason, i18n))
    }
  | _ => Null.make(fallbackUploadMessage(reason, i18n))
  }
