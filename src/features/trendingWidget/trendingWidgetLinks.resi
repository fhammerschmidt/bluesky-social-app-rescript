type topicInput = {rank: float, recId: Nullable.t<string>}
type topicClick = {path: string, rank: float, recId: option<string>}
type exploreClick = DiscoveryMetricPayloads.trendingWidgetExploreClick

let createWidgetTopicUrl: (string, topicInput) => string
let parseWidgetTopicClick: Url.t => option<topicClick>
let parseWidgetExploreClick: Url.t => option<exploreClick>
let stripWidgetTopicParams: string => string
