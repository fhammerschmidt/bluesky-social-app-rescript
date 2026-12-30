type liveCreate = {duration: float}

type liveCardOpen = {subject: string, from: [#post | #profile]}

type liveCardWatch = {subject: string}

type liveViewPost = {subject: string, feed?: string}

type liveEventsFeedBannerSeen = {feed: string, context: LiveEventTypes.metricContext}

type liveEventsHideAllFeedBanners = {context: LiveEventTypes.metricContext}
