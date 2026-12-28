import {type ReactNode} from 'react'

import {
  type AtmosphereContentMetricContext,
  type AtmosphereFeedInterstitial,
  type AtmosphereMetricContext,
  type AtmosphereProfilePressSource,
  type AtmosphereSurface,
} from './types'
type Scope = AtmosphereMetricContext & {isActive: boolean}
type Item = Omit<AtmosphereContentMetricContext, keyof AtmosphereMetricContext>
type AtmosphereMetricsSnapshot = {scope: Scope | null; item: Item | null}
export function AtmosphereMetricsScope(
  props: Scope & {children: ReactNode},
): ReactNode
export function useAtmosphereIsActive(): boolean
export function useAtmosphereMetricContext():
  AtmosphereMetricContext | undefined
export function useAtmosphereContentContext():
  AtmosphereContentMetricContext | undefined
export function useLogContentPress(): () => void
export function useLogProfilePress(
  source: AtmosphereProfilePressSource,
): (profileDid: string) => void
export function useLogContentAction(): (action: {
  kind: 'recommend' | 'favorite' | 'subscribe'
  action: 'add' | 'remove'
  source: 'card' | 'cardMenu'
}) => void
export function useAtmosphereMetricsSnapshot(): AtmosphereMetricsSnapshot
export function AtmosphereMetricsRestore(props: {
  snapshot: AtmosphereMetricsSnapshot
  surface: AtmosphereSurface
  children: ReactNode
}): ReactNode
export function AtmosphereContentItem(props: {
  item: Item | undefined
  children: ReactNode
}): ReactNode
export function useLogContentImpression<T>(
  items: readonly T[],
  getItems: (item: T, position: number) => Item | Item[] | undefined,
): (row: T, position: number | undefined) => void
export function useLogInterstitialSeen<T>(
  items: readonly T[],
  getSlot: (
    item: T,
    position: number,
  ) => {key: string; interstitial: AtmosphereFeedInterstitial} | undefined,
): (row: T, position: number | undefined) => void
