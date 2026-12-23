import {type Insets} from 'react-native'

import type * as bsky from '#/types/bsky'

export function useIsBetaBadgeVisible(
  profile: bsky.profile.AnyProfileView,
): boolean
export function BetaBadge(props: {
  profile: bsky.profile.AnyProfileView
  width: number
  padding: number
}): React.ReactElement | null
export function BetaBadgeButton(props: {
  profile: bsky.profile.AnyProfileView
  width: number
  padding: number
  hitSlop: Insets
}): React.ReactElement | null
