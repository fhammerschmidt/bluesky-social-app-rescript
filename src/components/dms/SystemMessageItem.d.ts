import {type ConvoItem} from '#/state/messages/convo/ConvoStateTypes'
import {type chat} from '#/lexicons'
export function SystemMessageItem(props: {
  item: ConvoItem & {type: 'system-message'}
  relatedProfiles: Map<string, chat.bsky.actor.defs.ProfileViewBasic>
}): React.ReactNode
