import {type Insets} from 'react-native'

import {type Shadow} from '#/state/cache/types'
import {type FullVerificationState} from '#/components/verification/verificationState'
import type * as bsky from '#/types/bsky'

export function shouldShowVerificationCheckButton(
  state: FullVerificationState,
): boolean
export function VerificationCheckButton(props: {
  profile: Shadow<bsky.profile.AnyProfileView>
  width: number
  hitSlop: Insets
}): React.ReactElement | null
