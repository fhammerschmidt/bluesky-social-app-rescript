import {type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'

export function FacePile(props: {
  profiles: app.bsky.actor.defs.ProfileViewBasic[]
  count?: number
  size?: number
  borderColor?: string
  style?: StyleProp<ViewStyle>
}): ReactNode
