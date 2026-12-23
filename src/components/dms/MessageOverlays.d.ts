import {type chat} from '#/lexicons'
import type * as bsky from '#/types/bsky'
type MessageDialogsContextType = {
  openDeleteMessage: (message: chat.bsky.convo.defs.MessageView) => void
  openReportMessage: (
    message: chat.bsky.convo.defs.MessageView,
    senderProfile: bsky.profile.AnyProfileView | undefined,
  ) => void
  openReactions: (message: chat.bsky.convo.defs.MessageView) => void
}
export function useMessageDialogs(): MessageDialogsContextType
export function MessageOverlays(props: {
  children: React.ReactNode
}): React.ReactNode
