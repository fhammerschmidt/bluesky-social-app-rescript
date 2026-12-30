type click = {context: [#widget], feedUri: option<string>, rank: float, recId: option<string>}

@send
external topicClick: (PostUi.analytics, @as("trendingTopic:click") _, click) => unit = "metric"

@send
external exploreClick: (
  PostUi.analytics,
  @as("trendingWidget:explore:click") _,
  TrendingWidgetLinks.exploreClick,
) => unit = "metric"
