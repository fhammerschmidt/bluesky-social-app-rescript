import {type ConvoItem} from '#/state/messages/convo/types'
export function MessageListError(props: {
  item: ConvoItem & {type: 'error'}
}): React.ReactNode
