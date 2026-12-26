import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'

export const POST_AVATAR_INSET: number
export function Post(props: {
  post: app.bsky.feed.defs.PostView
  showReplyLine?: boolean
  hideTopBorder?: boolean
  hideTopic?: boolean
  style?: StyleProp<ViewStyle>
  onBeforePress?: () => void
}): React.JSX.Element | null
export const make: typeof Post
