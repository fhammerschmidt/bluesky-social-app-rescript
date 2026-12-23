import {type PostDraft, type ThreadDraft} from './state/composer'
import {type VideoState} from './state/video'

export function allPostsWithinLimit(posts: PostDraft[]): boolean
export function hasPoll(posts: PostDraft[]): boolean
export function useValidateDraftTextOrError(
  posts: PostDraft[],
  setError: (error: string) => void,
): () => boolean
export function isComposerEmpty(posts: PostDraft[]): boolean
export function useMissingAltError(
  thread: ThreadDraft,
  requireAltTextEnabled: boolean,
): string | undefined
export function linkUris(posts: PostDraft[]): string[]
export function canPost(
  thread: ThreadDraft,
  options: {
    missingAltError: string | undefined
    hasUnavailableChatInvite: boolean
    hasPollEnded: boolean
  },
): boolean
export function getFilteredThread(thread: ThreadDraft): {
  type: 'none' | 'trailing-only' | 'non-trailing'
  filteredThread: ThreadDraft
}
export function firstErroredVideo(posts: PostDraft[]):
  | {
      postId: string
      video: VideoState
    }
  | undefined
