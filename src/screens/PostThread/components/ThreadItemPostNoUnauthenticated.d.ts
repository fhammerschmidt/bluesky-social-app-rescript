import {type ThreadItem} from '#/state/queries/usePostThread/types'
export function ThreadItemPostNoUnauthenticated(props: {
  item: Extract<ThreadItem, {type: 'threadPostNoUnauthenticated'}>
}): React.JSX.Element
export const make: typeof ThreadItemPostNoUnauthenticated
