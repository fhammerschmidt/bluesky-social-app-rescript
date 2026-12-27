import {type ConvoItem} from '#/state/messages/convo/ConvoStateTypes'

export type SystemMessageItem = Extract<ConvoItem, {type: 'system-message'}>

export type SystemMessageGroupItem = {
  type: 'system-message-group'
  key: string
  items: SystemMessageItem[]
}

export type SystemMessageDateDividerItem = {
  type: 'system-message-date-divider'
  key: string
  sentAt: string
}

export type RenderItem =
  ConvoItem | SystemMessageGroupItem | SystemMessageDateDividerItem

export function groupSystemMessages(items: ConvoItem[]): RenderItem[]
