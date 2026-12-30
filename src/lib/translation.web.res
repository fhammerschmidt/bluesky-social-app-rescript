module Context = TranslationContext
let guessLanguage = TranslationLanguage.guessLanguage
let translationState = dict{}
let acquireTranslation = _key => () => ()
let clearTranslation = _key => ()
type props = {children?: React.element}
@get external rawChildren: props => React.element = "children"

let useTranslate = (options: Context.options) => {
  let key = Context.optionKey(options)
  let context = Context.useTranslationContext()
  // Web always opens Google Translate and does not acquire focus references.
  let translate = React.useCallback2(
    JsPromise.assimilatedAsync(async params =>
      Context.request(
        context,
        JsObject.copy(params),
        {key, forceGoogleTranslate: Nullable.make(true)},
      )
    ),
    (key, context),
  )
  let clearTranslation = React.useCallback2(() => Context.clear(context, key), (key, context))
  {
    Context.translationState: Context.stateForStore(Context.state(context), key),
    translate,
    clearTranslation,
  }
}

let \"Provider" = React.component((props: props) => {
  let children = rawChildren(props)
  let analytics = PostUi.useAnalytics()
  let googleTranslate = TranslationUi.useGoogleTranslate()
  let translate = React.useCallback2(async (params, _) => {
    let text = Context.text(params)
    let expectedTargetLanguage = Context.expectedTargetLanguage(params)
    let expectedSourceLanguage = Context.expectedSourceLanguage(params)
    let possibleSourceLanguages = Context.possibleSourceLanguages(params)
    PostUi.metricEvent(
      analytics,
      MetricEvent.translate,
      {
        os: #web,
        possibleSourceLanguages,
        expectedTargetLanguage,
        textLength: Int.toFloat(String.length(text)),
        googleTranslate: true,
      },
    )->ignore
    (await googleTranslate(text, expectedTargetLanguage, expectedSourceLanguage))->ignore
  }, (analytics, googleTranslate))
  let ctx = React.useMemo1(
    () => {Context.acquireTranslation, clearTranslation, translate, translationState},
    [translate],
  )
  React.jsx(Context.\"Context"->React.Context.provider, {value: Nullable.make(ctx), children})
})

let make = \"Provider"
