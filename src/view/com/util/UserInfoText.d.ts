import {type StyleProp, type TextStyle} from 'react-native'

import {type app} from '#/lexicons'

export function UserInfoText(props: {
  did: string
  attr?: keyof app.bsky.actor.getProfile.$OutputBody
  loading?: string
  failed?: string
  prefix?: string
  style?: StyleProp<TextStyle>
}): React.ReactElement
