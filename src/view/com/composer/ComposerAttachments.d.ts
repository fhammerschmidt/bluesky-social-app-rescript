import {type ViewStyle} from 'react-native'
import {type AnimatedStyle} from 'react-native-reanimated'

import {
  type ComposerAction,
  type EmbedDraft,
  type PostAction,
  type PostDraft,
  type ThreadDraft,
} from './state/composer'

export function ComposerEmbeds(props: {
  embed: EmbedDraft
  dispatch: (action: PostAction) => void
  clearVideo: () => void
  canRemoveQuote: boolean
  isActivePost: boolean
  /** The poll card below brings its own top margin. */
  hasPoll?: boolean
}): React.ReactNode

export function ComposerPills(props: {
  isReply: boolean
  thread: ThreadDraft
  post: PostDraft
  dispatch: (action: ComposerAction) => void
  bottomBarAnimatedStyle: AnimatedStyle<ViewStyle>
}): React.ReactNode
