import {type ReactNode} from 'react'

import {type createPortalGroup} from '#/components/Portal'
import {type chat} from '#/lexicons'

export const ChatListItemPortal: ReturnType<typeof createPortalGroup>
export function ChatListItem(props: {
  convo: chat.bsky.convo.defs.ConvoView
  showMenu?: boolean
  selected?: boolean
  children?: ReactNode
}): ReactNode
