import {type PropsWithChildren, type ReactElement} from 'react'

import {type FeedDescriptor} from '#/state/queries/post-feed'

export function Provider(props: PropsWithChildren<{}>): ReactElement
export function useSelectedFeed(): FeedDescriptor | null
export function useSetSelectedFeed(): (feed: FeedDescriptor) => void
