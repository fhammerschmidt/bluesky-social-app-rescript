type trendingTopicsShow = {context: [#settings]}

type trendingTopicsHide = {context: [#settings | #sidebar | #interstitial | #"explore:trending"]}

type trendingTopicSeen = {
  context: [#sidebar | #interstitial | #explore],
  feedUri?: string,
  rank: float,
  feedSliceIndex?: float,
  recId?: string,
}

type trendingTopicClick = {
  context: [#sidebar | #interstitial | #explore | #widget],
  feedUri?: string,
  rank: float,
  feedSliceIndex?: float,
  recId?: string,
}

type trendingWidgetExploreClick = {size: option<string>}

type trendingVideosHide = {
  context: [#settings | #"interstitial:discover" | #"interstitial:explore"],
}

type videoCardClick = {context: [#"interstitial:discover" | #"interstitial:explore" | #feed]}

type exploreModuleSeen = {\"module": ExploreMetricModule.t}

type exploreModuleSearchButtonPress = {\"module": [#suggestedAccounts | #suggestedFeeds]}

type exploreSuggestedAccountsTabPressed = {tab: string}
