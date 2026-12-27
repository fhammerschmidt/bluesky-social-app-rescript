import {type PropsWithChildren, type ReactElement} from 'react'

import {type FeedDescriptor} from '#/state/queries/LegacyPostFeedQuery'

export function Provider(props: PropsWithChildren<{}>): ReactElement
export function useSelectedFeed(): FeedDescriptor | null
export function useSetSelectedFeed(): (feed: FeedDescriptor) => void
