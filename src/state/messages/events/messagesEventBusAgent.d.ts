import {type Client} from '@atproto/lex'

import {
  type MessagesEventBusEvent,
  type MessagesEventBusParams,
} from '#/state/messages/ChatEventBus'
export declare class MessagesEventBus {
  constructor(params: MessagesEventBusParams)
  updateClient(chatClient: Client): void
  requestPollInterval(interval: number): () => void
  getLatestRev(): string | undefined
  on(
    handler: (event: MessagesEventBusEvent) => void,
    options: {convoId?: string},
  ): () => void
  background(): void
  suspend(): void
  resume(): void
}
export declare function make(params: MessagesEventBusParams): MessagesEventBus
