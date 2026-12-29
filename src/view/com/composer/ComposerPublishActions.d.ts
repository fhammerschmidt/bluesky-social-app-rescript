import {type RefObject} from 'react'
import {type Client} from '@atproto/lex'
import {type I18n} from '@lingui/core'
import {type QueryClient} from '@tanstack/react-query'

import {type ResolvedLink} from '#/lib/api/resolve'
import {type NavigationProp} from '#/lib/routes/types'
import {type ComposerOpts} from '#/state/shell/ShellComposerState'
import {type PromptControlProps} from '#/components/Prompt'
import {type AnalyticsContextType} from '#/analytics'
import {type getFilteredThread} from './ComposerValidation'
import {
  type useCleanupPublishedDraftMutation,
  type useSaveDraftMutation,
} from './drafts/state/DraftQueries'
import {type ComposerAction, type ComposerState} from './state/composer'

// Temporary TypeScript boundary for ComposePost while its rendering is ported.
type SaveParams = {
  composerState: ComposerState
  saveDraft: ReturnType<typeof useSaveDraftMutation>['mutateAsync']
  dispatch: (action: ComposerAction) => void
  setError: (message: string) => void
  validateDraftTextOrError: () => boolean
  getDraftSaveError: (error: unknown) => string
}
type CloseSaveParams = SaveParams & {
  analytics: AnalyticsContextType
  onClose: () => void
}
type PublishParams = {
  analytics: AnalyticsContextType
  client: Client
  chatClient: Client
  pdsClient: Client
  queryClient: QueryClient
  topicsEnabled: boolean
  canPost: boolean
  isPublishing: boolean
  isSavingDraft: boolean
  currentLanguages: string[]
  onClose: () => void
  onPost: ComposerOpts['onPost']
  onPostSuccess: ComposerOpts['onPostSuccess']
  initQuote: ComposerOpts['quote']
  replyTo: ComposerOpts['replyTo']
  languagePrefs: {savePostLanguageToHistory: (language: string) => void}
  navigation: NavigationProp
  currentAccount: {handle?: string} | null | undefined
  composerState: ComposerState
  cleanupPublishedDraft: ReturnType<
    typeof useCleanupPublishedDraftMutation
  >['mutate']
  loadedDraftCreatedAt: string | null
  emptyPostsPromptControl: PromptControlProps
  getFilteredThread: () => ReturnType<typeof getFilteredThread>
  linkQueries: Array<{data: ResolvedLink | undefined}>
  dispatch: (action: ComposerAction) => void
  setPollQuestionErrorKey: (update: (previous: number) => number) => void
  skipEmptyConfirmedRef: RefObject<boolean>
  setPublishOnUpload: (value: boolean) => void
  setError: (message: string) => void
  setIsPublishing: (value: boolean) => void
  setPublishingStage: (stage: string) => void
  i18n: I18n
}

export function saveAndClose(params: CloseSaveParams): Promise<void>
export function saveCurrentDraft(
  params: SaveParams,
): Promise<{success: boolean}>
export function publish(params: PublishParams): Promise<void>
