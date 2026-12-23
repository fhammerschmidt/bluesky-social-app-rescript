import {type TriggerProps} from '#/components/Menu/types'
import {type chat} from '#/lexicons'
export function EmojiReactionPicker(props: {
  message: chat.bsky.convo.defs.MessageView
  children?: TriggerProps['children']
  onEmojiSelect: (emoji: string) => void
}): React.ReactNode
