import {type StyleProp, type View, type ViewStyle} from 'react-native'
import type Animated from 'react-native-reanimated'
import {type AnimatedRef} from 'react-native-reanimated'
import {type ImagePickerAsset} from 'expo-image-picker'
import {type RichText} from '@bsky/sdk/richtext'

import {type ComposerOptsPostRef} from '#/state/shell/ShellComposerState'
import {type usePromptControl} from '#/components/Prompt'
import {type useScrollTracker} from './ComposerLifecycle'
import {type DraftSummary} from './drafts/state/schema'
import {
  type ComposerAction,
  type ComposerState,
  type PostAction,
  type PostDraft,
} from './state/composer'
import {type NoVideoState, type VideoState} from './state/video'
import {type TextInputRef} from './text-input/TextInput.types'

export function ComposerFrame(props: {
  composerState: ComposerState
  activePost: PostDraft
  nextPost: PostDraft | undefined
  replyTo: ComposerOptsPostRef | undefined
  hasInitialQuote: boolean
  topicsEnabled: boolean
  textInputRef: React.RefObject<TextInputRef | null>
  openGallery?: boolean
  replyToLanguages: string[]
  currentLanguages: string[]
  languageNudgeAt: number
  onAcceptSuggestedLanguage: (language: string | null) => void
  onLanguageNudge: () => void
  onSelectLanguage: (language: string) => void
  dispatch: (action: PostAction) => void
  composerDispatch: (action: ComposerAction) => void
  selectVideo: (postId: string, asset: ImagePickerAsset) => unknown
  clearVideo: (postId: string) => void
  setError: (error: string) => void
  isPublishing: boolean
  isSavingDraft: boolean
  publishOnUpload: boolean
  publishingStage: string
  canPost: boolean
  isComposerEmpty: boolean
  allPostsWithinLimit: boolean
  hasPoll: boolean
  error: string
  missingAltError: string | undefined
  erroredVideo: VideoState | NoVideoState
  erroredVideoPostId: string | undefined
  viewStyles: StyleProp<ViewStyle>
  keyboardVerticalOffset: number
  scrollViewRef: AnimatedRef<Animated.ScrollView>
  scrollTracker: ReturnType<typeof useScrollTracker>
  onPressCancel: () => void
  onPressPublish: () => unknown
  handleSelectDraft: (draft: DraftSummary) => unknown
  saveCurrentDraft: () => Promise<{success: boolean}>
  handleClearComposer: () => void
  onComposerPostPublish: (richtext: RichText) => void
  scrollIntoView: (target: React.ComponentRef<typeof View>) => void
  pollQuestionErrorKey: number
  discardPromptControl: ReturnType<typeof usePromptControl>
  emptyPostsPromptControl: ReturnType<typeof usePromptControl>
  handleDiscard: () => void
  handleSaveDraft: () => unknown
  handleConfirmSkipEmpty: () => void
}): React.ReactNode
