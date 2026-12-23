import {type SystemMessageGroupItem} from '#/screens/Messages/components/groupSystemMessages'
import {type chat} from '#/lexicons'
export function SystemMessageGroup(props: {
  item: SystemMessageGroupItem
  expanded: boolean
  onToggle: (key: string) => void
  relatedProfiles: Map<string, chat.bsky.actor.defs.ProfileViewBasic>
}): React.ReactNode
