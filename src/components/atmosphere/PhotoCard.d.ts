import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'
export function PhotoCard(props: {
  view: app.bsky.embed.external.ViewGallery
  variant?: 'default' | 'compact'
  blur?: boolean
  onPressCallback?: () => void
  style?: StyleProp<ViewStyle>
}): React.ReactNode
