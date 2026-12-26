import {type app} from '#/lexicons'

export type PostThreadParams = Pick<
  app.bsky.unspecced.getPostThreadV2.$Params,
  'sort'
> & {
  anchor?: string
  view: 'tree' | 'linear'
}

export const postThreadQueryKeyRoot: 'post-thread-v2'
export const createPostThreadQueryKey: (
  props: PostThreadParams,
) => readonly ['post-thread-v2', PostThreadParams]
type OtherParams = Omit<
  app.bsky.unspecced.getPostThreadOtherV2.$Params,
  'anchor'
> & {anchor?: string}
export const createPostThreadOtherQueryKey: (
  props: OtherParams,
) => readonly ['post-thread-v2', 'other', OtherParams]
