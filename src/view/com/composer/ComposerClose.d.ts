import {type QueryClient} from '@tanstack/react-query'

import type * as Prompt from '#/components/Prompt'
import {type AnalyticsContextType} from '#/analytics'
import {type CancelRef} from './ComposerLifecycle'
import {
  type ComposerAction,
  type ComposerState,
  type PostAction,
  type PostDraft,
} from './state/composer'
import {type TextInputRef} from './text-input/TextInput.types'

export function useDispatchPost(
  dispatch: (action: ComposerAction) => void,
  activePostId: string,
): (action: PostAction) => void
export function useClearVideo(
  dispatch: (action: ComposerAction) => void,
): (postId: string) => void
export function useClose(
  closeComposer: () => void,
  queryClient: QueryClient,
): () => void
export function useDiscard(
  posts: PostDraft[],
  ax: AnalyticsContextType,
  onClose: () => void,
): () => void
export function useIsComposerEmpty(posts: PostDraft[]): boolean
export function useClearComposer(
  dispatch: (action: ComposerAction) => void,
  initInteractionSettings: Extract<
    ComposerAction,
    {type: 'clear'}
  >['initInteractionSettings'],
): () => void
export function useViewStyles(): {paddingTop: number; paddingBottom: number}
export function useCancel(
  isSavingDraft: boolean,
  textInputRef: React.RefObject<TextInputRef | null>,
  composerState: ComposerState,
  closeAllDialogs: () => boolean,
  discardPromptControl: ReturnType<typeof Prompt.usePromptControl>,
  onClose: () => void,
): () => void
export function useCancelHandle(
  cancelRef: React.RefObject<CancelRef | null> | undefined,
  onPressCancel: () => void,
  closeAllDialogs: () => boolean,
): void
