@val external dev: bool = "__DEV__"

type processTextExtras = {
  @as("android.intent.extra.PROCESS_TEXT") text: string,
  @as("android.intent.extra.PROCESS_TEXT_READONLY") readOnly: bool,
}

/** Deprecated: prefer useTranslate. This hook always links to Google Translate. */
let useGoogleTranslate = () => {
  let openLink = UseOpenLink.useOpenLink(None)
  React.useCallback1((text, targetLangCode, sourceLanguage) => {
    // Each call owns its URL. Keep the existing native await/catch boundary:
    // URL construction and the non-Android open are outside the raw catch.
    let translateUrl = ref("")
    let openTranslation = () => UseOpenLink.openOne(openLink, translateUrl.contents)
    let run = NativeControl.createConditionalAwaitChainGuard(
      () => {
        translateUrl.contents = LocaleHelpers.getTranslatorLink(
          text,
          targetLangCode,
          sourceLanguage,
        )
        if AppEnv.isAndroid {
          true
        } else {
          openTranslation()
          false
        }
      },
      () => ExpoIntentLauncher.getApplicationIcon("com.google.android.apps.translate"),
      (_, installed) => {
        if JsValue.isTruthy(installed) {
          Some({
            pending: ExpoIntentLauncher.startActivity(
              "android.intent.action.PROCESS_TEXT",
              {mimeType: "text/plain", extra: ({text, readOnly: true}: processTextExtras)},
            ),
          })
        } else {
          openTranslation()
          None
        }
      },
      () => (),
      reason => {
        if dev {
          Console.error(reason)
        }
        openTranslation()
      },
    )
    run()
  }, [openLink])
}
