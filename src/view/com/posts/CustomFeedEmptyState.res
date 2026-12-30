module Style = NativeStyle
type props = {}

let container = Style.Object(
  dict{
    "height": JsValue.toUnknown("100%"),
    "paddingVertical": JsValue.toUnknown(40),
    "paddingHorizontal": JsValue.toUnknown(30),
  },
)

@react.componentWithProps
let make = (_: props) => {
  let analytics = Analytics.useAnalytics()
  let {feedSourceInfo} = FeedFeedback.useFeedFeedbackContext()
  let {currentAccount} = SessionContexts.useSession()
  let hasLoggedDiscoverEmptyError = React.useRef(false)
  let logDiscoverEmptyError = React.useEffectEvent(did => {
    hasLoggedDiscoverEmptyError.current = true
    Analytics.metricEvent(
      analytics :> Analytics.baseContext,
      MetricEvent.feedDiscoverEmptyError,
      {userDid: did},
      None,
    )
  })
  let did = currentAccount->Option.map(account => account.did)
  React.useEffect2(() => {
    switch (feedSourceInfo, did) {
    | (Nullable.Value(info), Some(did))
      if JsValue.isTruthy(did) &&
      FeedSourceInfo.uri(info) === FeedRootUi.discoverFeedUri &&
      !hasLoggedDiscoverEmptyError.current =>
      logDiscoverEmptyError(did)
    | _ => ()
    }
    None
  }, (feedSourceInfo, did))
  let {translate} = Lingui.useLingui()
  let palette = UsePalette.usePalette(#default)
  let navigation = ReactNavigation.useNavigation()
  let onPressFindAccounts = FeedAvailability.useFindAccounts(navigation)
  <NativeView style=container>
    {FeedAvailability.searchIcon(palette.text)}
    <Text kind=#"xl-medium" style={Style.Array([FeedAvailability.textCenter, palette.text])}>
      {Lingui.trans(
        Lingui.msg({
          message: "This feed is empty! You may need to follow more users or tune your language settings.",
        }),
      )}
    </Text>
    {FeedAvailability.findAccounts(translate, onPressFindAccounts)}
  </NativeView>
}

let \"CustomFeedEmptyState" = make
