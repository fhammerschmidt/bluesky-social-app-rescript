import {type StyleProp, type ViewStyle} from 'react-native'

import {type Features} from '#/analytics'
import {type app} from '#/lexicons'

export function KnownLikers(props: {
  post: app.bsky.feed.defs.PostView
  feature: Features
  outerStyle?: StyleProp<ViewStyle>
}): React.ReactElement | null
