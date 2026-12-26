import {
  type PostThreadParams,
  type ThreadItem,
} from '#/state/queries/usePostThread'
export const ThreadItemReadMore: React.NamedExoticComponent<{
  item: Extract<ThreadItem, {type: 'readMore'}>
  view: PostThreadParams['view']
}>
export const make: typeof ThreadItemReadMore
