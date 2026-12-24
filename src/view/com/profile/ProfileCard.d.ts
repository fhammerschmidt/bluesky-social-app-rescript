import {type GestureResponderEvent} from 'react-native'

import type * as bsky from '#/types/bsky'

export declare function ProfileCardWithFollowBtn(props: {
  profile: bsky.profile.AnyProfileView
  noBorder?: boolean
  logContext?: 'ProfileCard' | 'StarterPackProfilesList'
  position?: number
  contextProfileDid?: string
  onPress?: (e: GestureResponderEvent) => void
}): React.JSX.Element | null
export {ProfileCardWithFollowBtn as make}
