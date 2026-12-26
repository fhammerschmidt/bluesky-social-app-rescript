@tag("status")
type shareResult =
  | @as("shared") Shared({target: Nullable.t<string>})
  | @as("dismissed") Dismissed({})

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isIos: bool = "IS_IOS"

let toShareResult = (action, target) =>
  if action == NativeShare.sharedAction {
    Shared({
      target: switch target {
      | Nullable.Value(_) => target
      | _ => Nullable.undefined
      },
    })
  } else {
    Dismissed({})
  }

let copiedToast = () =>
  RescriptUi.Toast.showRaw(JsValue.toUnknown(Lingui.t`Copied to clipboard`), {kind: #success})

let shareUrl = async url => {
  if isAndroid {
    if NativeShare.Bluesky.isAvailable {
      let result = await NativeShare.Bluesky.shareText(url)
      Some(toShareResult(NativeShare.Bluesky.action(result), NativeShare.Bluesky.target(result)))
    } else {
      (await NativeShare.shareMessage({message: url}))->ignore
      None
    }
  } else if isIos {
    let result = await NativeShare.shareUrl({url: url})
    Some(toShareResult(NativeShare.action(result), NativeShare.activityType(result)))
  } else {
    ExpoClipboard.setStringAsync(url)->ignore
    copiedToast()
    None
  }
}

let simpleShareText = async text => {
  if isAndroid || isIos {
    (await NativeShare.shareMessage({message: text}))->ignore
  } else {
    (await ExpoClipboard.setStringAsync(text))->ignore
    copiedToast()
  }
}
