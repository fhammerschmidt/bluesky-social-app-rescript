import {type DialogControlProps} from '#/components/Dialog'
import {type chat} from '#/lexicons'
type Reaction = {
  key: string
  value: string
  senders: chat.bsky.convo.defs.ReactionViewSender[]
  count: number
}
export function groupReactions(
  reactions: chat.bsky.convo.defs.ReactionView[] | undefined,
): Reaction[]
export function ReactionsDialog(props: {
  control: DialogControlProps
  relatedProfiles: Map<string, chat.bsky.actor.defs.ProfileViewBasic>
  message: chat.bsky.convo.defs.MessageView
  onClose?: () => void
}): React.ReactNode
