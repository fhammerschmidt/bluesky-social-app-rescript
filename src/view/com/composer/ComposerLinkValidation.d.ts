import {type ResolvedLink} from '#/lib/api/resolve'
import {type AnalyticsContextType} from '#/analytics'
import {
  type ComposerAction,
  type PostDraft,
  type ThreadDraft,
} from './state/composer'

export function useQuoteValidation(
  uri: string | undefined,
  quote: ResolvedLink | undefined,
  error: unknown,
  thread: ThreadDraft,
  dispatch: (action: ComposerAction) => void,
): void
export function hasUnavailableChatInvite(
  queries: Array<{data: ResolvedLink | undefined}>,
): boolean
export function useDraftSaveError(): (error: unknown) => string
export function reportDraftSaved(
  ax: AnalyticsContextType,
  posts: PostDraft[],
  isNewDraft: boolean,
): void
export function validatePublishPolls(
  posts: PostDraft[],
  dispatch: (action: ComposerAction) => void,
  setPollQuestionErrorKey: React.Dispatch<React.SetStateAction<number>>,
): boolean
