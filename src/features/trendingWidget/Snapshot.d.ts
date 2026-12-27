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
): void
