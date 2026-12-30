type t = private string
@inline("trendingTopics") let trendingTopics: t
@inline("trendingVideos") let trendingVideos: t
@inline("suggestedAccounts") let suggestedAccounts: t
@inline("suggestedFeeds") let suggestedFeeds: t
@inline("suggestedStarterPacks") let suggestedStarterPacks: t
let feed: string => t
