import {type ReactElement, type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type ProfileLink} from '../profileLinkTypes'
export function linkFaviconUrl(
  link: ProfileLink,
  did: string | undefined,
): string | undefined
export function LinkFavicon(props: {
  uri: string
  size: number
  fallback: ReactNode
  style?: StyleProp<ViewStyle>
}): ReactNode
export function ButtonFavicon(props: {uri: string}): ReactElement
