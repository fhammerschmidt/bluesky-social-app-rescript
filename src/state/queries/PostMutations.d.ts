import {type AtUriString} from '@atproto/syntax'
import {type UseMutationResult} from '@tanstack/react-query'

import {type Shadow} from '#/state/cache/types'
import {type Metrics} from '#/analytics/metrics'
import {type app} from '#/lexicons'

type Post = Shadow<app.bsky.feed.defs.PostView>
type Via = {uri: string; cid: string}
type Toggle<T> = readonly [() => Promise<T>, () => Promise<T>]
export function usePostLikeMutationQueue(
  post: Post,
  viaRepost: Via | undefined,
  feedDescriptor: string | undefined,
  logContext: Metrics['post:like']['logContext'],
): Toggle<AtUriString | undefined>
export function usePostRepostMutationQueue(
  post: Post,
  viaRepost: Via | undefined,
  feedDescriptor: string | undefined,
  logContext: Metrics['post:repost']['logContext'],
): Toggle<AtUriString | undefined>
export function usePostDeleteMutation(): UseMutationResult<
  void,
  Error,
  {uri: string}
>
export function useThreadMuteMutationQueue(
  post: Post,
  rootUri: string,
): readonly [boolean, () => Promise<boolean>, () => Promise<boolean>]
