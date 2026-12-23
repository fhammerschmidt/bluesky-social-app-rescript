import {type StyleProp, type ViewStyle} from 'react-native'
import {type AnimatedStyle} from 'react-native-reanimated'

import {type DraftSummary} from './drafts/state/schema'
import {type NoVideoState, type VideoState} from './state/video'

export function ComposerTopBar(props: {
  isPublishing: boolean
  isSavingDraft: boolean
  publishingStage: string
  canPost: boolean
  isReply: boolean
  isPublishQueued: boolean
  isThread: boolean
  onCancel: () => void
  onPublish: () => void
  onSelectDraft: (draft: DraftSummary) => void
  onSaveDraft: () => Promise<{success: boolean}>
  onDiscard: () => void
  isEmpty: boolean
  isDirty: boolean
  isEditingDraft: boolean
  canSaveDraft: boolean
  hasPoll: boolean
  textLength: number
  topBarAnimatedStyle: AnimatedStyle<ViewStyle>
  children?: React.ReactNode
}): React.ReactNode

export function AltTextReminder(props: {error: string}): React.ReactNode

export function ErrorBanner(props: {
  error: string
  videoState: VideoState | NoVideoState
  clearError: () => void
  clearVideo: () => void
}): React.ReactNode

export function ToolbarWrapper(props: {
  style: StyleProp<ViewStyle>
  children: React.ReactNode
}): React.ReactNode

export function VideoUploadToolbar(props: {state: VideoState}): React.ReactNode
