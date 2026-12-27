import {type filterTrends} from '#/state/queries/trending/useGetTrendsQuery'
import {type TrendingWidgetCopy} from '#/features/trendingWidget/Snapshot'

type BackgroundConfig = {
  contentLanguages: string[]
  copy: TrendingWidgetCopy
  interests: string
  mutedWords: Parameters<typeof filterTrends>[1]
}

export function registerTrendingWidgetBackgroundTask(): Promise<void>

export function unregisterTrendingWidgetBackgroundTask(): Promise<void>

export function saveTrendingWidgetBackgroundConfig(
  _config: BackgroundConfig,
): Promise<void>

export function clearTrendingWidgetBackgroundConfig(): Promise<void>
