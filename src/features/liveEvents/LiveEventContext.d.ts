import {type PropsWithChildren, type ReactElement} from 'react'

import {type LiveEventsWorkerResponse} from './types'

export const DEFAULT_LIVE_EVENTS: LiveEventsWorkerResponse
export function Provider(props: PropsWithChildren): ReactElement
export function prefetchLiveEvents(): Promise<void>
export function useLiveEvents(): LiveEventsWorkerResponse
export function useUserPreferencedLiveEvents(): LiveEventsWorkerResponse
export function useActiveLiveEventFeedUris(): Set<string>
