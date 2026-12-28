import {type ReactNode} from 'react'
import {type StyleProp, type TextStyle} from 'react-native'

import type * as bsky from '#/types/bsky'
export function PrimaryText(props: {
  style?: StyleProp<TextStyle>
  children: ReactNode
}): ReactNode
export function SecondaryText(props: {
  numberOfLines?: number
  style?: StyleProp<TextStyle>
  children: ReactNode
}): ReactNode
export function Strong(props: {
  children: ReactNode
  style?: StyleProp<TextStyle>
}): ReactNode
export function useDisplayName(profile: bsky.profile.AnyProfileView): string
export function Name(props: {profile: bsky.profile.AnyProfileView}): ReactNode
export function Timestamp(props: {date: string}): ReactNode
