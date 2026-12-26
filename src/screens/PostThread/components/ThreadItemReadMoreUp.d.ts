import {type ThreadItem} from '#/state/queries/usePostThread'
export const ThreadItemReadMoreUp: React.NamedExoticComponent<{
  item: Extract<ThreadItem, {type: 'readMoreUp'}>
}>
export const make: typeof ThreadItemReadMoreUp
