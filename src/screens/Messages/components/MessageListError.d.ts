import {type ConvoItem} from '#/state/messages/convo/ConvoStateTypes'
export function MessageListError(props: {
  item: ConvoItem & {type: 'error'}
}): React.ReactNode
