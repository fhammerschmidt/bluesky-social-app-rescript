import {type StyleProp, type ViewStyle} from 'react-native'

import {type ItemFocusProps} from '#/components/Gallery/GenericGallery'
import {type app} from '#/lexicons'
import {type PreviewProps, type PublicApiProps} from './types'
export function PublicationCard(
  props: PreviewProps &
    PublicApiProps & {
      view: app.bsky.embed.external.ViewArticlePublication
      variant?: 'default' | 'compact'
      themed?: boolean
      forceMobileLayout?: boolean
      style?: StyleProp<ViewStyle>
      focusProps?: ItemFocusProps
    },
): React.ReactNode
