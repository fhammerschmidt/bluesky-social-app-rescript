import {type Insets} from 'react-native'

import {type com} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export function isBotAccount(profile: {
  did: string
  labels?: com.atproto.label.defs.Label[]
}): boolean
export function BotBadge(props: {
  profile: bsky.profile.AnyProfileView
  alwaysShow?: boolean
  width: number
}): React.ReactElement | null
export function BotBadgeButton(props: {
  profile: bsky.profile.AnyProfileView
  width: number
  hitSlop: Insets
}): React.ReactElement | null
