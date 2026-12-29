import {type AtmosphereTab} from '#/components/atmosphere/metrics/types'
export function useTabMetrics(tabs: readonly AtmosphereTab[]): {
  page: number
  isShowing: boolean
  onPageSelected: (index: number) => void
}
