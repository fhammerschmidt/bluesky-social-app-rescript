type plainChange = {feedUrl: string}

type exploreChange = {feedUrl: string, logContext: [#Explore], recId: string, position: float}

type homeFeedDisplayed = {index: float, feedType: string, feedUrl: string, reason?: string}

type feedEndReached = {feedType: string, feedUrl: string, itemCount: float}

type feedRefresh = {
  feedType: string,
  feedUrl: string,
  reason: [#"pull-to-refresh" | #"soft-reset" | #"load-latest"],
}

type feedSuggestionSeen = {feedUrl: string, logContext: [#Explore], recId?: string, position: float}

type feedClickthrough = {count: float, feed: string}

type feedDiscoverEmptyError = {userDid: string}

type profileCardSeen = {
  profileDid: string,
  position?: float,
  contextProfileDid?: string,
  sort?: [#latest | #top],
}

type linkClicked = {domain: string, url: string}

type desktopFeedsFeedClick = {feedUri: string, feedDescriptor: string}

type postViewCountsShow = {context: [#settings | #interstitial]}
