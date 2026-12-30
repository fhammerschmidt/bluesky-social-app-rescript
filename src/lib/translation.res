module Context = TranslationContext
let guessLanguage = TranslationLanguage.guessLanguage

type props = {children?: React.element}
@get external rawChildren: props => React.element = "children"

let useTranslate = (options: Context.options) => {
  let key = Context.optionKey(options)
  let rawForce = Context.optionForce(options)
  let forceGoogleTranslate = if rawForce === Nullable.undefined {
    Nullable.make(false)
  } else {
    rawForce
  }
  let context = Context.useTranslationContext()
  ReactNavigation.useFocusEffectCleanup(
    React.useCallback2(() => Context.acquire(context, key), (key, context)),
  )
  let translate = React.useCallback3(
    JsPromise.assimilatedAsync(async params =>
      Context.request(context, JsObject.copy(params), {key, forceGoogleTranslate})
    ),
    (context, forceGoogleTranslate, key),
  )
  let clearTranslation = React.useCallback2(() => Context.clear(context, key), (context, key))
  let storedTranslations = Context.state(context)
  let translationState = React.useMemo2(
    () => Context.stateForStore(storedTranslations, key),
    (storedTranslations, key),
  )
  React.useMemo3(
    () => {Context.translationState, translate, clearTranslation},
    (clearTranslation, translationState, translate),
  )
}

let \"Provider" = React.component((props: props) => {
  let children = rawChildren(props)
  let state = ReactState.DictUpdate.useState(dict{})->JsArray.babelPair
  let translationState = JsArray.pairFirst(state)
  let setTranslationState = JsArray.pairSecond(state)
  // Keep the focus reference counts outside state to avoid provider rerenders.
  let refCounts = React.useRef(Map.make())
  let isPruneScheduled = React.useRef(false)
  let analytics = PostUi.useAnalytics()
  let langPrefs = TranslationUi.useLanguagePrefs()
  let {translate: l} = Lingui.useLingui()
  let googleTranslate = TranslationUi.useGoogleTranslate()
  let acquireTranslation = React.useCallback0(key => {
    refCounts.current->Map.set(
      key,
      JsMap.getOptional(refCounts.current, key)->Option.getOr(0.0) + 1.0,
    )
    () => {
      let newCount = JsMap.getOptional(refCounts.current, key)->Option.getOr(1.0) - 1.0
      if newCount > 0.0 {
        refCounts.current->Map.set(key, newCount)
      } else {
        refCounts.current->Map.delete(key)->ignore

        // A release can be followed by an acquire for the same key during
        // the same effect flush. Prune only once that flush has finished.
        if !isPruneScheduled.current {
          isPruneScheduled.current = true
          Timer.queueMicrotask(
            () => {
              isPruneScheduled.current = false
              setTranslationState(
                Modify(
                  previous => {
                    let keysToDelete =
                      previous
                      ->Dict.keysToArray
                      ->Array.filter(key => !Map.has(refCounts.current, key))
                    if Array.length(keysToDelete) == 0 {
                      previous
                    } else {
                      let next = JsObject.copy(previous)
                      keysToDelete->Array.forEach(key => JsObject.deleteProperty(next, key)->ignore)
                      next
                    }
                  },
                ),
              )
            },
          )
        }
      }
    }
  })
  let clearTranslation = React.useCallback0(key => {
    TranslationUi.configureLayout()
    setTranslationState(
      Modify(
        previous => {
          let next = JsObject.copy(previous)
          JsObject.deleteProperty(next, key)->ignore
          next
        },
      ),
    )
  })
  let translate = React.useCallback4(
    NativeControl.createAwaitBranchGuard((params, options: Context.options) => {
      let text = Context.text(params)
      let expectedTargetLanguage = Context.expectedTargetLanguage(params)
      let expectedSourceLanguage = Context.expectedSourceLanguage(params)
      let possibleSourceLanguages = Context.possibleSourceLanguages(params)
      let forceGoogleTranslateOverride = Context.forceGoogleTranslate(params)
      let key = Context.optionKey(options)
      let forceGoogleTranslate = Context.optionForce(options)
      let shouldForceGoogleTranslate = switch forceGoogleTranslateOverride {
      | Nullable.Value(_) => JsValue.isTruthy(forceGoogleTranslateOverride)
      | _ => JsValue.isTruthy(forceGoogleTranslate)
      }
      TranslationUi.requestMetric(
        analytics,
        #translate,
        {
          os: (NativeApi.Platform.os :> string),
          possibleSourceLanguages,
          expectedTargetLanguage,
          textLength: String.length(text),
          googleTranslate: shouldForceGoogleTranslate,
        },
      )->ignore
      if shouldForceGoogleTranslate || !TranslationUi.isTranslationSupported {
        NativeControl.Forward({
          run: () => googleTranslate(text, expectedTargetLanguage, expectedSourceLanguage),
        })
      } else {
        TranslationUi.configureLayout()
        setTranslationState(Modify(previous => Context.setKey(previous, key, Context.Loading({}))))
        Handled({
          run: () =>
            TranslationAttempt.attemptTranslation(
              text,
              expectedTargetLanguage,
              expectedSourceLanguage,
            ),
          onSuccess: result => {
            TranslationUi.resultMetric(
              analytics,
              #"translate:result",
              {
                success: true,
                os: (NativeApi.Platform.os :> string),
                possibleSourceLanguages,
                expectedSourceLanguage: switch expectedSourceLanguage {
                | Nullable.Value(_) => expectedSourceLanguage
                | _ => Nullable.null
                },
                expectedTargetLanguage,
                resultSourceLanguage: result.sourceLanguage,
                resultTargetLanguage: Nullable.make(result.targetLanguage),
                textLength: String.length(text),
              },
            )->ignore
            TranslationUi.configureLayout()
            setTranslationState(
              Modify(
                previous =>
                  Context.setKey(
                    previous,
                    key,
                    Context.Success({
                      translatedText: result.translatedText,
                      sourceLanguage: result.sourceLanguage,
                      targetLanguage: result.targetLanguage,
                      postLanguages: possibleSourceLanguages,
                    }),
                  ),
              ),
            )
          },
          onFailure: error => {
            TranslationUi.warn(
              TranslationUi.logger,
              "Failed to translate text on device",
              {"safeMessage": error},
            )->ignore
            TranslationUi.resultMetric(
              analytics,
              #"translate:result",
              {
                success: false,
                os: (NativeApi.Platform.os :> string),
                possibleSourceLanguages,
                expectedSourceLanguage: switch expectedSourceLanguage {
                | Nullable.Value(_) => expectedSourceLanguage
                | _ => Nullable.null
                },
                expectedTargetLanguage,
                resultSourceLanguage: Nullable.null,
                resultTargetLanguage: Nullable.null,
                textLength: String.length(text),
              },
            )->ignore
            let errorMessage = l(Lingui.msgTag`Device failed to translate :(`)
            let errorMessage =
              JsPromise.errorMessageProperty(error) == TranslationAttempt.sameAsSourceLanguage
                ? l(Lingui.msgTag`Translation to the same language is unavailable on your device.`)
                : errorMessage
            let errorMessage =
              JsPromise.errorMessageProperty(error) == TranslationAttempt.emptyResult
                ? l(Lingui.msgTag`No translation received from your device.`)
                : errorMessage
            let errorMessage = if (
              JsValue.isTruthy(expectedSourceLanguage) &&
              String.includes(JsPromise.errorMessageProperty(error), "Invalid source language")
            ) {
              l(
                Lingui.msgTag`${Lingui.Text(
                  LocaleHelpers.codeToLanguageName(
                    Nullable.getUnsafe(expectedSourceLanguage),
                    langPrefs.appLanguage,
                  ),
                )} is not supported by your device.`,
              )
            } else {
              errorMessage
            }
            TranslationUi.configureLayout()
            setTranslationState(
              Modify(
                previous => Context.setKey(previous, key, Context.Error({message: errorMessage})),
              ),
            )
          },
        })
      }
    }),
    (analytics, googleTranslate, l, langPrefs.appLanguage),
  )
  let ctx = React.useMemo4(
    () => {Context.acquireTranslation, clearTranslation, translate, translationState},
    (acquireTranslation, clearTranslation, translate, translationState),
  )
  React.jsx(Context.\"Context"->React.Context.provider, {value: Nullable.make(ctx), children})
})

let make = \"Provider"
