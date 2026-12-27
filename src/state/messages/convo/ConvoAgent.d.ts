import type {$Typed, Client} from '@atproto/lex'

import type {ProfileShadow} from '#/state/cache/profileShadow'
import type {MessagesEventBusError} from '#/state/messages/ChatEventBus'
import type {ConvoWithDetails, GroupConvoMember} from '#/components/dms/util'
import type {app, chat} from '#/lexicons'
import type {
  ConvoDispatch,
  ConvoEvent,
  ConvoItem,
  ConvoParams,
  ConvoState,
} from './ConvoStateTypes'

export declare class Convo {
  constructor(params: ConvoParams)
  convoId: string
  convo: ConvoWithDetails | undefined
  sender: chat.bsky.actor.defs.ProfileViewBasic | undefined
  recipients: chat.bsky.actor.defs.ProfileViewBasic[] | undefined
  snapshot: ConvoState | undefined
  updateClient(chatClient: Client): void
  subscribe(subscriber: () => void): () => void
  getSnapshot(): ConvoState
  dispatch(action: ConvoDispatch): void
  maybeRecoverFromNetworkError(): void
  init(): void
  resume(): void
  background(): void
  suspend(): void
  fetchConvo(): Promise<{convo: chat.bsky.convo.defs.ConvoView}>
  refreshConvo(): Promise<void>
  fetchMemberList(): Promise<void>
  fetchMessageHistory(): Promise<void>
  onFirehoseConnect(): void
  onFirehoseError(error?: MessagesEventBusError): void
  onFirehoseGap(): void
  ingestFirehose(events: chat.bsky.convo.getLog.$OutputBody['logs']): void
  sendMessage(
    message: chat.bsky.convo.defs.MessageInput,
    optimisticEmbedView?:
      | $Typed<app.bsky.embed.record.View>
      | $Typed<chat.bsky.embed.joinLink.View>,
    optimisticReplyTo?: $Typed<chat.bsky.convo.defs.MessageView>,
  ): void
  markConvoAccepted(): void
  updateMuted(muted: boolean): void
  updateGroupName(name: string): void
  updateGroupMembers(members: GroupConvoMember[], memberCount: number): void
  updateJoinLink(joinLink: chat.bsky.group.defs.JoinLinkView | undefined): void
  updateLockStatus(
    lockStatus: chat.bsky.convo.defs.ConvoLockStatus,
    lockStatusModerationOverride: boolean,
  ): void
  processPendingMessages(): Promise<void>
  batchRetryPendingMessages(): Promise<void>
  deleteMessage(messageId: string): Promise<void>
  on(handler: (event: ConvoEvent) => void): () => void
  getItems(): ConvoItem[]
  addReaction(messageId: string, emoji: string): Promise<void>
  removeReaction(messageId: string, emoji: string): Promise<void>
  mergeProfileShadow(did: string, shadow: Partial<ProfileShadow>): void
}
export declare function make(params: ConvoParams): Convo
export declare function isConvoItemMessage(
  item: ConvoItem,
): item is Extract<
  ConvoItem,
  {type: 'message' | 'deleted-message' | 'pending-message'}
>
