// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type StyleProp, type ViewStyle} from 'react-native'
import {type UriString} from '@atproto/lex'

import {type Gif} from '#/features/gifPicker/types'
export function ExternalEmbedGif(props: {
  onRemove: () => void
  gif: Gif
}): React.JSX.Element
export function ExternalEmbedLink(props: {
  uri: UriString
  hasQuote: boolean
  onRemove: () => void
  style?: StyleProp<ViewStyle>
}): React.JSX.Element | null
