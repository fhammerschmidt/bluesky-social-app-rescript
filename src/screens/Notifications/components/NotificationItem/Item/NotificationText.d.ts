import {type ReactNode} from 'react'
import {type StyleProp, type TextStyle} from 'react-native'

import type * as bsky from '#/types/bsky'
export function PrimaryText(props: {
  style?: StyleProp<TextStyle>
  children: ReactNode
}): ReactNode
export function Name(props: {profile: bsky.profile.AnyProfileView}): ReactNode
