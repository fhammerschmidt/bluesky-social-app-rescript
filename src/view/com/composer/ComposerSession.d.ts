import {type ImagePickerAsset} from 'expo-image-picker'

import {type ComposerOpts} from '#/state/shell/ShellComposerState'
import {type AnalyticsContextType} from '#/analytics'
import {type RestoredVideo} from './drafts/state/DraftRestore'
import {type DraftSummary} from './drafts/state/schema'
import {type ComposerAction, type PostDraft} from './state/composer'

export function useLoadDraft(
  dispatch: (action: ComposerAction) => void,
  restoreVideo: (postId: string, videoInfo: RestoredVideo) => Promise<void>,
  ax: AnalyticsContextType,
  setLoadedDraftCreatedAt: (createdAt: string) => void,
): (summary: DraftSummary) => Promise<void>
export function useInitVideo(
  asset: ComposerOpts['videoUri'],
  activePostId: string,
  selectVideo: (postId: string, asset: ImagePickerAsset) => Promise<void>,
): void
export function useComposerOpen(
  ax: AnalyticsContextType,
  logContext: ComposerOpts['logContext'],
  replyTo: ComposerOpts['replyTo'],
  initQuote: ComposerOpts['quote'],
  initQuoteUri: ComposerOpts['quoteUri'],
): void
export function confirmSkipEmpty(
  ref: React.RefObject<boolean>,
  onPressPublish: () => Promise<void>,
): () => void
export function usePostPublish(onPressPublish: () => Promise<void>): () => void
export function usePublishOnUpload(
  posts: PostDraft[],
  onPressPublish: () => Promise<void>,
  publishOnUpload: boolean,
  setPublishOnUpload: (value: boolean) => void,
): void
