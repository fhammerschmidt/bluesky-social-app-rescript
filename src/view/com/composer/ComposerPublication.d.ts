import {type I18n} from '@lingui/core'

import {type ResolvedLink} from '#/lib/api/resolve'
import {type ComposerOpts} from '#/state/shell/ShellComposerState'
import {type AnalyticsContextType} from '#/analytics'
import {type ComposerState, type PostDraft} from './state/composer'

export function hasPendingVideo(posts: PostDraft[]): boolean
export function publishedTopicValues(posts: PostDraft[]): string[]
export function reportPublishedVideos(posts: PostDraft[]): void
export function publishErrorMessage(
  error: unknown,
  posts: PostDraft[],
  i18n: I18n,
): string
export function reportPublishMetrics(
  ax: AnalyticsContextType,
  postUri: string | undefined,
  posts: PostDraft[],
  replyTo: ComposerOpts['replyTo'],
  currentLanguages: string[],
  queries: Array<{data: ResolvedLink | undefined}>,
): void
export function finishPublishing(
  ax: AnalyticsContextType,
  postUri: string | undefined,
  replyTo: ComposerOpts['replyTo'],
  state: ComposerState,
  loadedDraftCreatedAt: string | null,
  cleanup: (args: {draftId: string; originalLocalRefs: Set<string>}) => void,
  languagePrefs: {savePostLanguageToHistory: (language: string) => void},
  currentLanguages: string[],
): void
