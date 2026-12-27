import {type StyleProp, type TextStyle} from 'react-native'

import {type ConvoItem} from '#/state/messages/convo/ConvoStateTypes'
import {type chat} from '#/lexicons'
export type MessageItemNeighbor =
  | chat.bsky.convo.defs.MessageView
  | chat.bsky.convo.defs.DeletedMessageView
  | null
type Item = ConvoItem & {type: 'message' | 'pending-message'}
export const MessageItem: React.NamedExoticComponent<{
  item: Item
  isGroupChat?: boolean
  prevMessage: MessageItemNeighbor
  nextMessage: MessageItemNeighbor
  relatedProfiles: Map<string, chat.bsky.actor.defs.ProfileViewBasic>
}>
export const MessageItemMetadata: React.NamedExoticComponent<{
  item: Item
  style: StyleProp<TextStyle>
}>
