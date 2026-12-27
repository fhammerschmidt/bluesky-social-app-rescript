type media = {uri: string, width: float, height: float}

type composerParams = {
  text: option<string>,
  imageUris?: array<media>,
  videoUri?: media,
  quoteUri: option<RescriptAtproto.AtUri.uriString>,
  logContext: [#Deeplink],
}

type composer = {openComposer: composerParams => unit}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

type updateApi = {tryApplyUpdate: (string, Null.t<string>) => unit}

@module("#/lib/hooks/useOTAUpdates")
external useApplyPullRequestOTAUpdate: unit => updateApi = "useApplyPullRequestOTAUpdate"

type metricData = {to: string, referrer: string, hostname: string}

@send
external referrerReceived: (
  PostUi.analytics,
  @as("deepLink:referrerReceived") _,
  metricData,
) => unit = "metric"

type click = {context: [#widget], feedUri: option<string>, rank: float, recId: option<string>}

@send
external topicClick: (PostUi.analytics, @as("trendingTopic:click") _, click) => unit = "metric"

@send
external exploreClick: (
  PostUi.analytics,
  @as("trendingWidget:explore:click") _,
  TrendingWidgetLinks.exploreClick,
) => unit = "metric"
