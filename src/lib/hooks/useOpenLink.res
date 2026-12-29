type options = {preferNativeApp?: bool}
type t = (string, option<bool>, option<bool>) => unit
// Preserve the original JS callback forms for callers with omitted options.
@send external openOne: (t, @as(json`undefined`) _, string) => unit = "call"
@send external openWithOverride: (t, @as(json`undefined`) _, string, bool) => unit = "call"

type linkMetric = {domain: string, url: string}
@send external linkClicked: (PostUi.analytics, [#"link:clicked"], linkMetric) => unit = "metric"
@val external dev: bool = "__DEV__"

@module("#/logger") @scope("logger")
external browserError: (string, {message: JsPromise.reason}) => unit = "error"

type browserChoice = Ask | InApp | System

let browserChoice = (override, enabled) =>
  switch (override, enabled) {
  | (None, None) => Ask
  | (Some(true), _) | (None, Some(true)) => InApp
  | _ => System
  }

let useOpenLink = (options: option<options>): t => {
  let preferNativeApp =
    options->Option.flatMap(options => options.preferNativeApp)->Option.getOr(false)
  let analytics = PostUi.useAnalytics()
  let enabled = InAppBrowser.useInAppBrowser()
  let theme = RescriptUi.useTheme()
  let dialogContext = DialogContext.useDialogContext()
  let {inAppBrowserConsentControl} = GlobalDialogControls.useGlobalDialogsControlContext()
  React.useCallback6((url, override, shouldProxy) => {
    let url = if UrlHelpers.isBskyRSSUrl(url) && UrlHelpers.isRelativeUrl(url) {
      UrlHelpers.createBskyAppAbsoluteUrl(url)
    } else {
      url
    }
    if !UrlHelpers.isBskyAppUrl(url) {
      linkClicked(analytics, #"link:clicked", {domain: UrlHelpers.toNiceDomain(url), url})
    }
    let openInBrowser = () => {
      let href = if !UrlHelpers.isBskyAppUrl(url) && shouldProxy->Option.getOr(false) {
        UrlHelpers.createProxiedUrl(url)
      } else {
        url
      }
      if AppEnv.isNative && !String.startsWith(href, "mailto:") {
        switch browserChoice(override, enabled) {
        | Ask =>
          let consent = () => {
            inAppBrowserConsentControl.open_(href)
            ()
          }
          if dialogContext.isWithinDialog {
            dialogContext.close(Some(consent))
          } else {
            consent()
          }
        | InApp =>
          ExpoWebBrowser.openBrowserAsync(
            href,
            {
              presentationStyle: ExpoWebBrowser.fullScreen,
              toolbarColor: RescriptUi.backgroundColor(theme.atoms.bg),
              controlsColor: theme.palette.primary_500,
              createTask: false,
            },
          )
          ->JsPromise.catchRaw(error => {
            if dev {
              browserError("Could not open web browser", {message: error})
            }
            NativeApi.Linking.openURL(href)->ignore
          })
          ->ignore
        | System => NativeApi.Linking.openURL(href)->ignore
        }
      } else {
        NativeApi.Linking.openURL(href)->ignore
      }
      ()
    }
    let handedOff = if AppEnv.isNative && preferNativeApp && Option.isNone(override) {
      try {
        let destination = Url.make(url)
        if (
          (Url.protocol(destination) === "https:" || Url.protocol(destination) === "http:") &&
            Url.hostname(destination) !== "bsky.app"
        ) {
          NativeAppLink.tryOpen(url)
          ->JsPromise.thenWithRejection(
            opened => {
              if !opened {
                openInBrowser()
              }
            },
            _ => openInBrowser(),
          )
          ->ignore
          true
        } else {
          false
        }
      } catch {
      | _ => false
      }
    } else {
      false
    }
    if !handedOff {
      openInBrowser()
    }
  }, (analytics, enabled, inAppBrowserConsentControl, theme, dialogContext, preferNativeApp))
}
