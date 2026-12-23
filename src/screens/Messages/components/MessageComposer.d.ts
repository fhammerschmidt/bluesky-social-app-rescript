import {type ReactNode} from 'react'
import {type $Typed} from '@atproto/lex'

import {type chat} from '#/lexicons'
import {type MessageEmbedState} from './MessageInputEmbed'

export function MessageComposer(props: {
  textInputId?: string
  onSendMessage: (
    message: string,
    embed?: MessageEmbedState,
    replyTo?: $Typed<chat.bsky.convo.defs.MessageView>,
  ) => void
  messageEmbed: MessageEmbedState | undefined
  setEmbed: (embedUrl: string | undefined) => void
  children?: ReactNode
  loading?: boolean
}): ReactNode
