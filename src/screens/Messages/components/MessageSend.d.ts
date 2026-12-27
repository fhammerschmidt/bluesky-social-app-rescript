import {type $Typed} from '@atproto/lex'

import {type ActiveConvoStates} from '#/state/messages/convo/convoProvider'
import {type useGetJoinLinkPreview} from '#/state/queries/joinLinks'
import {type useGetPost} from '#/state/queries/post'
import {type useAppviewClient} from '#/state/session'
import {type useAnalytics} from '#/analytics'
import {type chat} from '#/lexicons'
import {type MessageEmbedState} from './MessageInputEmbed'

export function send(
  context: {
    appviewClient: ReturnType<typeof useAppviewClient>
    convoState: ActiveConvoStates
    getPost: ReturnType<typeof useGetPost>
    getJoinLinkPreview: ReturnType<typeof useGetJoinLinkPreview>
    hasSession: boolean
    accountDid: string | undefined
    analytics: ReturnType<typeof useAnalytics>
    beforeSend: () => void
  },
  text: string,
  embedState: MessageEmbedState | undefined,
  reply: $Typed<chat.bsky.convo.defs.MessageView> | undefined,
): Promise<void>
