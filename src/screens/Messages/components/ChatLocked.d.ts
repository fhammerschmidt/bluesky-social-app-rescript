import {type ConvoWithDetails} from '#/components/dms/util'
export function ChatLocked(props: {
  convo: Extract<ConvoWithDetails, {kind: 'group'}>
}): React.ReactNode
