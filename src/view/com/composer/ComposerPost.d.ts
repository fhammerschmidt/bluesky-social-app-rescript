import {type View} from 'react-native'
import {type ImagePickerAsset} from 'expo-image-picker'
import {type RichText} from '@bsky/sdk/richtext'

import {type ComposerAction, type PostDraft} from './state/composer'
import {type TextInputRef} from './text-input/TextInput.types'

export function ComposerPost(props: {
  post: PostDraft
  dispatch: (action: ComposerAction) => void
  textInputRef: React.RefObject<TextInputRef | null> | null
  topicsEnabled: boolean
  topicDisabled: boolean
  isActive: boolean
  isReply: boolean
  isFirstPost: boolean
  isLastPost: boolean
  isPartOfThread: boolean
  canRemovePost: boolean
  canRemoveQuote: boolean
  onClearVideo: (postId: string) => void
  onSelectVideo: (
    postId: string,
    asset: ImagePickerAsset,
  ) => void | Promise<void>
  onError: (error: string) => void
  onPublish: (richtext: RichText) => void
  pollQuestionErrorKey?: number
  onPollErrorShown?: (errorView: React.ComponentRef<typeof View>) => void
}): React.ReactNode
