import {type Client} from '@atproto/lex'
import {type I18n} from '@lingui/core'

import {type NavigationProp} from '#/lib/routes/types'
import {
  type ComposerOpts,
  type OnPostSuccessData,
} from '#/state/shell/ShellComposerState'
import {type PostDraft} from './state/composer'

export function waitForPublishedThread(
  client: Client,
  postUri: string,
  expectedCount: number,
): Promise<NonNullable<OnPostSuccessData>['posts']>
export function complete(
  client: Client,
  initQuote: ComposerOpts['quote'],
  replyTo: ComposerOpts['replyTo'],
  postUri: string | undefined,
  postSuccessData: OnPostSuccessData,
  onPost: ComposerOpts['onPost'],
  onPostSuccess: ComposerOpts['onPostSuccess'],
  onClose: () => void,
  posts: PostDraft[],
  currentAccount: {handle?: string} | null | undefined,
  navigation: NavigationProp,
  i18n: I18n,
): void
