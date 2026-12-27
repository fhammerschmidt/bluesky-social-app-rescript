import {type Client} from '@atproto/lex'
export function restrictChatSettings(props: {
  client: Client
  restrictIncoming?: boolean
  restrictGroupInvites?: boolean
}): Promise<void>
