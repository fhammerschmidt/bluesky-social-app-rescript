type step = [
  | #notInstalled
  | #checkInstalled
  | #clipboard
  | #openUrl
  | #shareToPackage
  | #unsupported
  | #unknown
]

@module("#/components/ShareDialog/OpenSharePlatformError") @instanceOf("OpenSharePlatformError")
type platformError = private JsError.t

@new @module("./OpenSharePlatformError")
external makeError: (step, string) => platformError = "OpenSharePlatformError"

type errorConstructor

@module("./OpenSharePlatformError")
external errorConstructor: errorConstructor = "OpenSharePlatformError"

let \"OpenSharePlatformError" = errorConstructor

type result = {copiedLink: bool}
type options = {paste: Nullable.t<bool>}
@get external paste: options => Nullable.t<bool> = "paste"

let needsPaste = id =>
  ShareCatalogUi.isIos &&
  switch ShareCatalogUi.getPlatform(id).ios {
  | Some(ios) => ios.copyAndOpen->Option.getOr(false)
  | _ => false
  }

let hasPasteFallback = id =>
  ShareCatalogUi.isIos &&
  switch ShareCatalogUi.getPlatform(id).ios {
  | Some(ios) => ios.pasteFallback->Option.getOr(false)
  | _ => false
  }

let redactLink = (message, url) => {
  let forms = [url]
  try {forms->Array.push(decodeURIComponent(url))->ignore} catch {
  | _ => ()
  }
  let redacted = `${JsArray.getNumberIndex(String.split(url, ":"), 0.0)}:<link>`
  forms->Array.reduce(message, (text, form) => String.replaceAll(text, form, redacted))
}

let step = (name, run, url) =>
  NativeControl.awaitWithMappedError(run, reason => {
    let message = JsPromise.errorMessage(reason)
    let message = JsValue.isTruthy(url) ? redactLink(message, Nullable.getUnsafe(url)) : message
    JsValue.toUnknown(makeError(name, message))
  })

let openSharePlatform = async (id, content: ShareCatalogUi.content, options) => {
  let paste =
    options === Nullable.undefined ? Nullable.make(false) : paste(Nullable.getUnsafe(options))
  let platform = ShareCatalogUi.getPlatform(id)
  if ShareCatalogUi.isIos && Option.isSome(platform.ios) {
    let ios = Option.getUnsafe(platform.ios)
    if ios.copyAndOpen->Option.getOr(false) || JsValue.isTruthy(paste) {
      let appUrl = `${Option.getUnsafe(ios.scheme)}://`
      if (
        !(
          await step(
            #checkInstalled,
            () => NativeApi.Linking.canOpenURL(appUrl),
            Nullable.undefined,
          )
        )
      ) {
        JsExn.throw(makeError(#notInstalled, `${(id :> string)} is not installed`))
      }
      let _ = await step(
        #clipboard,
        () => ExpoClipboard.setUrlAsync(content.url),
        Nullable.undefined,
      )
      let _ = await step(#openUrl, () => NativeApi.Linking.openURL(appUrl), Nullable.make(appUrl))
      {copiedLink: true}
    } else {
      let shareUrl = Option.getUnsafe(ios.getShareUrl)(content)
      let _ = await step(
        #openUrl,
        () => NativeApi.Linking.openURL(shareUrl),
        Nullable.make(shareUrl),
      )
      {copiedLink: false}
    }
  } else if ShareCatalogUi.isAndroid && Option.isSome(platform.android) {
    let android = Option.getUnsafe(platform.android)
    if android.directShare->Option.getOr(false) {
      let packages = await step(
        #checkInstalled,
        () => NativeShare.Bluesky.getInstalledPackages(Option.getUnsafe(android.packages)),
        Nullable.undefined,
      )
      let pkg = JsArray.BabelHead.readNullable(
        JsArray.BabelHead.fromArray(packages->Nullable.toOption->Option.getOr([])),
      )
      if !JsValue.isTruthy(pkg) {
        JsExn.throw(makeError(#notInstalled, `${(id :> string)} is not installed`))
      }
      let _ = await step(
        #shareToPackage,
        () => NativeShare.Bluesky.shareTextToPackage(content.url, Nullable.getUnsafe(pkg)),
        Nullable.undefined,
      )
      {copiedLink: false}
    } else {
      let shareUrl = Option.getUnsafe(android.getShareUrl)(content)
      let _ = await step(
        #openUrl,
        () => NativeApi.Linking.openURL(shareUrl),
        Nullable.make(shareUrl),
      )
      {copiedLink: false}
    }
  } else {
    JsExn.throw(makeError(#unsupported, `${(id :> string)} is not supported on this platform`))
  }
}

module ErrorView = {
  @@warning("-37")

  @unboxed
  type reason =
    | PlatformError(platformError)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  external fromRaw: JsPromise.reason => reason = "%identity"
  @get external step: platformError => step = "step"

  let errorStep = reason =>
    switch fromRaw(reason) {
    | PlatformError(error) => step(error)
    | _ => #unknown
    }
}

let errorStep = ErrorView.errorStep
