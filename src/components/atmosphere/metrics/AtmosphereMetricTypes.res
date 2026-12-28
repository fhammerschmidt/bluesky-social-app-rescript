type tab = [#combined | #apps]
type surface = [#tab | #activityList | #appDialog]
type interstitial = [#featuredApps | #recommendedPublications | #liveNow]
type feedInterstitial = [#featuredApps | #recommendedPublications]
type context = {tab?: tab, surface: surface}
type scope = {...context, isActive: bool}

type itemRest = {
  position: int,
  interstitial?: interstitial,
  activityCollection?: string,
  activityGrouping?: [#single | #actorGroup | #subjectGroup],
  activityGroupPosition?: int,
  activityGroupMoreCount?: int,
  recommendationPlacement?: [#mixed | #tail],
  recommendationSource?: string,
}

type item = {...itemRest, uri: string, collection: string, authorDid: string}
type contentContext = {...context, ...item}

type action = {
  kind: [#recommend | #favorite | #subscribe],
  action: [#add | #remove],
  source: [#card | #cardMenu],
}

type contentAction = {...contentContext, ...action}

type profilePress = {
  ...context,
  profileDid: string,
  source: [#activityHeader | #cardMenu | #liveNowRow],
}

type interstitialSeen = {...context, interstitial: feedInterstitial, position: int}
type tabDisplayed = {tab: tab, previousTab?: tab}
type tabDuration = {tab: tab, durationMs: float, endReason: [#switched | #blurred | #backgrounded]}
type load = {...context, state: [#error | #populated | #empty], itemCount: int}
type pageLoaded = {...context, pageIndex: int, itemCount: int, totalItemCount: int}

@send
external contentMetric: (
  PostUi.analytics,
  [#"atmosphere:content:press" | #"atmosphere:content:impression"],
  contentContext,
) => unit = "metric"

@send
external contentActionMetric: (
  PostUi.analytics,
  @as("atmosphere:content:action") _,
  contentAction,
) => unit = "metric"

@send
external profilePressMetric: (
  PostUi.analytics,
  @as("atmosphere:profile:press") _,
  profilePress,
) => unit = "metric"

@send
external interstitialMetric: (
  PostUi.analytics,
  @as("atmosphere:interstitial:seen") _,
  interstitialSeen,
) => unit = "metric"

@send
external displayedMetric: (
  PostUi.analytics,
  @as("atmosphere:tab:displayed") _,
  tabDisplayed,
) => unit = "metric"

@send
external durationMetric: (PostUi.analytics, @as("atmosphere:tab:duration") _, tabDuration) => unit =
  "metric"

@send
external loadedMetric: (PostUi.analytics, @as("atmosphere:content:loaded") _, load) => unit =
  "metric"

@send
external pageLoadedMetric: (
  PostUi.analytics,
  @as("atmosphere:list:pageLoaded") _,
  pageLoaded,
) => unit = "metric"

@send
external refreshMetric: (PostUi.analytics, @as("atmosphere:content:refresh") _, context) => unit =
  "metric"

// Analytics payloads preserve their actual sparse JS field sets when combining
// the typed portions. Object.assign here accepts only those concrete records.
type identity = {uri: string, collection: string, authorDid: string}

@val @scope("Object")
external withIdentity: (@as(json`{}`) _, itemRest, identity) => item = "assign"

@val @scope("Object")
external withContext: (@as(json`{}`) _, context, item) => contentContext = "assign"

@val @scope("Object")
external withAction: (@as(json`{}`) _, contentContext, action) => contentAction = "assign"

type groupViewAll = {
  ...context,
  subjectCount: int,
  position: int,
  activityCollection: string,
  source: [#sentence | #moreRow],
}

@send
external viewAllMetric: (
  PostUi.analytics,
  @as("atmosphere:activity:group:viewAll") _,
  groupViewAll,
) => unit = "metric"

@send
external featuredSeeMoreMetric: (
  PostUi.analytics,
  @as("atmosphere:interstitial:featuredApps:seeMore") _,
  context,
) => unit = "metric"

type liveNowSeenContext = {...context, streamCount: int}

@send
external liveNowSeen: (
  PostUi.analytics,
  @as("atmosphere:interstitial:liveNow:seen") _,
  liveNowSeenContext,
) => unit = "metric"
