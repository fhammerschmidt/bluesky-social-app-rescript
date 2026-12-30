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

type liveNowSeenContext = {...context, streamCount: int}

type feedbackOpen = {tab: tab}
type menu = [#share | #options]

type menuAction = [
  | #copyLink
  | #share
  | #createPost
  | #sendViaChat
  | #showMore
  | #showLess
  | #viewExternal
  | #viewProfile
  | #report
]

type menuOpened = {...contentContext, menu: menu}
type menuActionPayload = {...menuOpened, action: menuAction, reportCollection?: string}

type appFields = {
  appProfileDid: option<string>,
  appUrl: option<string>,
  appCategory: option<string>,
  position: int,
  hasSocialProof: bool,
  selectedCategory: option<string>,
}

type appContext = {...context, ...appFields, interstitial?: interstitial}
type categorySelected = {...context, category: string, previousCategory: string, resultCount: int}
