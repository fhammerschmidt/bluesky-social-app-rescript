import {type ReactNode} from 'react'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useTrendingSettings(): {
  trendingDisabled: boolean
  trendingVideoDisabled: boolean
}
export function useTrendingSettingsApi(): {
  setTrendingDisabled(value: boolean): void
  setTrendingVideoDisabled(value: boolean): void
}
