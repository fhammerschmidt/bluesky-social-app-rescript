import {type $Typed} from '@atproto/lex'

import {type app, type chat} from '#/lexicons'
import {type Convo} from './agent'
export declare function queueMessage(
  service: Convo,
  message: chat.bsky.convo.defs.MessageInput,
  optimisticEmbedView:
    | $Typed<app.bsky.embed.record.View>
    | $Typed<chat.bsky.embed.joinLink.View>
    | undefined,
  optimisticReplyTo: $Typed<chat.bsky.convo.defs.MessageView> | undefined,
): void
export declare function processPendingMessages(service: Convo): Promise<void>
export declare function batchRetryPendingMessages(service: Convo): Promise<void>
export declare function deleteMessage(
  service: Convo,
  messageId: string,
): Promise<void>
