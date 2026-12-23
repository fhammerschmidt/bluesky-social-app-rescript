import {type ConvoWithDetails} from '#/components/dms/util'
export function ChatEnded(props: {
  convo: Extract<ConvoWithDetails, {kind: 'group'}>
}): React.ReactNode
