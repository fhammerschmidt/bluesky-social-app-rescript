module Style = NativeStyle

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"

type readiness =
  | Waiting
  | Ready(ProfileListScreenUi.preferences, array<FeedQueries.savedFeedSourceInfo>)

let readiness = (preferences, pinnedFeeds, isLoading) =>
  switch (preferences->Nullable.toOption, pinnedFeeds->Nullable.toOption) {
  | (Some(preferences), Some(feeds)) if !isLoading => Ready(preferences, feeds)
  | _ => Waiting
  }

let styles = NativeApi.StyleSheet.create({
  "loading": Style.Object(
    dict{
      "height": JsValue.toUnknown("100%"),
      "alignContent": JsValue.toUnknown("center"),
      "justifyContent": JsValue.toUnknown("center"),
      "paddingBottom": JsValue.toUnknown(100),
    },
  ),
})

let shouldShowSplash = currentAccount =>
  if isWeb && !JsValue.isTruthy(currentAccount) {
    switch Url.params(BrowserLocation.search)->Url.get("splash") {
    | Null.Value("true") => true
    | _ => false
    }
  } else {
    false
  }

let \"HomeScreen" = React.component((props: HomeScreenUi.props) => {
  let {setShowLoggedOut} = HomeScreenUi.useLoggedOutViewControls()
  let preferences = ProfileListScreenUi.usePreferencesQuery()->HomeScreenUi.preferencesData
  let currentAccount = BadgeUi.useSession()->HomeScreenUi.currentAccount
  let pinnedQuery = FeedQueries.usePinnedFeedsInfos()
  let pinnedFeedInfos = pinnedQuery->ReactQuery.fullDataObserved
  let isLoading = pinnedQuery->ReactQuery.fullLoadingObserved

  React.useEffect5(() => {
    if shouldShowSplash(currentAccount) {
      setShowLoggedOut(true)
    } else {
      let params = props->HomeScreenUi.route->HomeScreenUi.params
      if (
        JsValue.isTruthy(currentAccount) && props->HomeScreenUi.route->HomeScreenUi.name == "Start"
      ) {
        switch Nullable.toOption(params) {
        | Some(params)
          if JsValue.isTruthy(HomeScreenUi.packName(params)) &&
          JsValue.isTruthy(HomeScreenUi.rkey(params)) =>
          props
          ->HomeScreenUi.navigation
          ->ReactNavigation.navigateWithParams(
            "StarterPack",
            {
              "rkey": HomeScreenUi.rkey(params),
              "name": HomeScreenUi.packName(params),
            },
          )
        | _ => ()
        }
      }
    }
    None
  }, (
    currentAccount,
    props->HomeScreenUi.navigation,
    props->HomeScreenUi.route->HomeScreenUi.name,
    props->HomeScreenUi.route->HomeScreenUi.params,
    setShowLoggedOut,
  ))

  switch readiness(preferences, pinnedFeedInfos, isLoading) {
  | Ready(preferences, pinnedFeedInfos) =>
    <LayoutHeaderUi.Screen testID="HomeScreen" noInsetTop={isNative}>
      <HomeScreenUi.HeaderModeProvider>
        {React.jsx(
          HomeScreenReady.make,
          dict{
            ...Bindings.JsObject.omitOwnEnumerable(props, []),
            "preferences": JsValue.toUnknown(preferences),
            "pinnedFeedInfos": JsValue.toUnknown(pinnedFeedInfos),
          },
        )}
      </HomeScreenUi.HeaderModeProvider>
    </LayoutHeaderUi.Screen>
  | Waiting =>
    <LayoutHeaderUi.Screen>
      <LayoutHeaderUi.Center style={styles["loading"]}>
        <NativeControls.BareActivityIndicator size=#large />
      </LayoutHeaderUi.Center>
    </LayoutHeaderUi.Screen>
  }
})

let make = \"HomeScreen"
