import {type ReactNode} from 'react'

import type * as bsky from '#/types/bsky'

export function ChatProfileTabs(props: {
  testID?: string
  profiles: bsky.profile.AnyProfileView[]
  onRemove?: (did: string) => void
}): ReactNode
