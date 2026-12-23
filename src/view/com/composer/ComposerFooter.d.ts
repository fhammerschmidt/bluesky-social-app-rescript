import {type ImagePickerAsset} from 'expo-image-picker'

import {type PostAction, type PostDraft} from './state/composer'
import {type TextInputRef} from './text-input/TextInput.types'

export function ComposerFooter(props: {
  post: PostDraft
  dispatch: (action: PostAction) => void
  canAddPoll: boolean
  showAddButton: boolean
  onError: (error: string) => void
  onSelectVideo: (
    postId: string,
    asset: ImagePickerAsset,
  ) => void | Promise<void>
  onAddPost: () => void
  currentLanguages: string[]
  onSelectLanguage: (language: string) => void
  languageNudgeAt: number
  openGallery?: boolean
  textInputRef: React.RefObject<TextInputRef | null>
}): React.ReactNode
