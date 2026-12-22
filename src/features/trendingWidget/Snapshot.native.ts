import TrendingTopicsWidget from '#/features/trendingWidget/TrendingTopicsWidget'
import {createWidgetTopicUrl} from '#/features/trendingWidget/trendingWidgetLinks'
import {type app} from '#/lexicons'

export type TrendingWidgetCopy = {
  emptyMessage: string
  shortTitle: string
  title: string
}

type Trend = app.bsky.unspecced.getTrends.$OutputBody['trends'][number]

export function updateTrendingWidgetSnapshot(
  trends: Trend[],
  copy: TrendingWidgetCopy,
  recId?: string,
) {
  TrendingTopicsWidget.updateSnapshot({
    emptyMessage: copy.emptyMessage,
    shortTitle: copy.shortTitle,
    title: copy.title,
    topics: trends.map((trend, index) => ({
      displayName: trend.displayName,
      description: trend.description,
      destination: createWidgetTopicUrl(trend.link, {rank: index + 1, recId}),
    })),
  })
}
