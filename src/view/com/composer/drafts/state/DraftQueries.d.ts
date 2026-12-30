import {
  type InfiniteData,
  type UseInfiniteQueryResult,
  type UseMutationResult,
} from '@tanstack/react-query'

import {type ComposerState} from '#/view/com/composer/state/composer'
import {type app} from '#/lexicons'
import {type DraftSummary} from '../DraftTypes'

// Temporary TypeScript boundary for the composer root and original tests.
type DraftPage = {cursor: string | undefined; drafts: DraftSummary[]}
type SaveInput = {composerState: ComposerState; existingDraftId?: string}
type SaveResult = {
  draftId: string
  draft: app.bsky.draft.defs.Draft
  localRefPaths: Map<string, string>
  originalLocalRefs: Set<string> | undefined
}
type DeleteInput = {draftId: string; draft: app.bsky.draft.defs.Draft}
type CleanupInput = {draftId: string; originalLocalRefs: Set<string>}

export function useDraftsQuery(): UseInfiniteQueryResult<
  InfiniteData<DraftPage, string | undefined>
>
export function useSaveDraftMutation(): UseMutationResult<
  SaveResult,
  Error,
  SaveInput
>
export function useDeleteDraftMutation(): UseMutationResult<
  void,
  Error,
  DeleteInput
>
export function useCleanupPublishedDraftMutation(): UseMutationResult<
  void,
  Error,
  CleanupInput
>
