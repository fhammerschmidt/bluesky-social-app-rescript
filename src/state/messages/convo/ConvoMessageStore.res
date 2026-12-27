module State = ConvoStateTypes

// All messages stored by the service share these fields. A width coercion
// retains the original SDK value rather than constructing a replacement.
type stored = {@as("$type") tag?: string, id: string, rev: string}

type pending = {
  id: string,
  message: State.messageInput,
  optimisticEmbedView?: State.optimisticEmbed,
  optimisticReplyTo?: State.message,
}

type pendingFailure = [#recoverable | #unrecoverable]
type historyError = {retry: unit => unit}

// The long-lived conversation store owns independent asynchronous work and
// immutable externally visible snapshots. Its lifecycle is a genuine variant.
type phase =
  Uninitialized | Initializing | Ready | Backgrounded | Suspended | Failed(State.error) | Disabled

type convoResponse = {convo: DmLexicon.convo}

type service = {
  id: string,
  senderUserDid: string,
  mutable sender: option<ProfileModeration.view>,
  mutable recipients: option<array<ProfileModeration.view>>,
  convoId: string,
  mutable chatClient: RescriptAtproto.Client.t,
  events: ChatEventBus.t,
  mutable convo: option<Util.convoWithDetails>,
  mutable phase: phase,
  mutable snapshot: option<State.t>,
  mutable profileShadows: Map.t<string, ProfileShadow.patch>,
  emitter: EventEmitter3.t,
  mutable isProcessingPendingMessages: bool,
  mutable oldestRev: Nullable.t<string>,
  mutable latestRev: option<string>,
  mutable pastMessages: Map.t<string, stored>,
  mutable newMessages: Map.t<string, stored>,
  mutable pendingMessages: Map.t<string, pending>,
  mutable deletedMessages: Set.t<string>,
  mutable relatedProfiles: Map.t<string, ProfileModeration.view>,
  mutable updatesDuringResync: option<Map.t<string, Null.t<State.message>>>,
  mutable historyGeneration: float,
  mutable isFetchingHistory: bool,
  mutable needsResync: bool,
  mutable isResyncing: bool,
  mutable pendingMessageFailure: Null.t<pendingFailure>,
  mutable fetchMessageHistoryError: option<historyError>,
  mutable firehoseError: option<ChatEventBus.busError>,
  mutable pendingFetchConvo: option<promise<convoResponse>>,
  mutable requestedPollInterval: option<unit => unit>,
  mutable cleanupFirehoseConnection: option<unit => unit>,
  mutable subscribers: array<unit => unit>,
  mutable cleanupProfileShadowListener: option<unit => unit>,
  commit: unit => unit,
  getSnapshot: unit => State.t,
  subscribe: (unit => unit) => unit => unit,
  dispatch: State.action => unit,
  updateClient: RescriptAtproto.Client.t => unit,
  init: unit => unit,
  resume: unit => unit,
  background: unit => unit,
  suspend: unit => unit,
  on: (State.event => unit) => unit => unit,
  getItems: unit => array<State.item>,
  fetchConvo: unit => promise<convoResponse>,
  refreshConvo: unit => promise<unit>,
  fetchMemberList: unit => promise<unit>,
  fetchMessageHistory: unit => promise<unit>,
  resync: unit => promise<unit>,
  startNewHistoryGeneration: unit => unit,
  maybeRecoverFromNetworkError: unit => unit,
  onFirehoseConnect: unit => unit,
  onFirehoseError: option<ChatEventBus.busError> => unit,
  onFirehoseGap: unit => unit,
  ingestFirehose: array<unknown> => unit,
  sendMessage: State.sendMessage,
  processPendingMessages: unit => promise<unit>,
  batchRetryPendingMessages: unit => promise<unit>,
  deleteMessage: string => promise<unit>,
  addReaction: (string, string) => promise<unit>,
  removeReaction: (string, string) => promise<unit>,
  markConvoAccepted: unit => unit,
  updateMuted: bool => unit,
  updateGroupName: string => unit,
  updateGroupMembers: (array<ProfileModeration.view>, float) => unit,
  updateJoinLink: option<GroupChatQueryTypes.link> => unit,
  updateLockStatus: (string, bool) => unit,
  mergeProfileShadow: (string, ProfileShadow.patch) => unit,
  applyProfileShadows: unit => unit,
}

let commit = (service: service) => service.commit()
let applyProfileShadows = (service: service) => service.applyProfileShadows()
let maybeRecoverFromNetworkError = (service: service) => service.maybeRecoverFromNetworkError()

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external messageSchema: LexiconBindings.schema<State.message> = "messageView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external deletedSchema: LexiconBindings.schema<State.deletedMessage> = "deletedMessageView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external systemSchema: LexiconBindings.schema<State.systemMessage> = "systemMessageView"

let narrowStored = raw =>
  switch LexiconBindings.asType(messageSchema, raw) {
  | Nullable.Value(view) => Some(view :> stored)
  | _ =>
    switch LexiconBindings.asType(deletedSchema, raw) {
    | Nullable.Value(view) => Some(view :> stored)
    | _ =>
      switch LexiconBindings.asType(systemSchema, raw) {
      | Nullable.Value(view) => Some(view :> stored)
      | _ => None
      }
    }
  }

let toDeletedMessage = (message: State.message): State.deletedMessage => {
  tag: "chat.bsky.convo.defs#deletedMessageView",
  id: message.id,
  rev: message.rev,
  sender: message.sender,
  sentAt: message.sentAt,
}

let tombstoneDeletedReplyTo = (deletedMessages, message: State.message) =>
  switch LexiconBindings.asType(messageSchema, message.replyTo) {
  | Nullable.Value(reply) if deletedMessages->Set.has(reply.id) =>
    GroupChatQueryTypes.copyUpdate(message, () => {"replyTo": toDeletedMessage(reply)})
  | _ => message
  }

let toItem = (service, message: stored): option<State.item> =>
  switch LexiconBindings.asType(messageSchema, message) {
  | Nullable.Value(message) =>
    Some(
      Message({
        key: message.id,
        message: tombstoneDeletedReplyTo(service.deletedMessages, message),
      }),
    )
  | _ =>
    switch LexiconBindings.asType(deletedSchema, message) {
    | Nullable.Value(message) => Some(DeletedMessage({key: message.id, message}))
    | _ =>
      switch LexiconBindings.asType(systemSchema, message) {
      | Nullable.Value(message) => Some(SystemMessage({key: message.id, message}))
      | _ => None
      }
    }
  }

// A message input and the override contain every required message-view field.
// Keep the full open input object (including native enumerable symbols) as the
// original native Object.assign/web spread did, rather than listing only known
// input fields in a literal. The local view has no arbitrary caller.
type viewSender = {@as("$type") tag: string, did: string}

type viewFields = {
  embed: option<State.optimisticEmbed>,
  replyTo: option<stored>,
  @as("$type") tag: string,
  id: string,
  rev: string,
  sentAt: string,
  sender: viewSender,
}

let optimisticMessageView = (service, pending: pending): State.message => {
  let replyTo =
    pending.optimisticReplyTo->Option.map(reply =>
      service.deletedMessages->Set.has(reply.id)
        ? (toDeletedMessage(reply) :> stored)
        : (reply :> stored)
    )
  let view = GroupChatQueryTypes.copyUpdate(pending.message, (): viewFields => {
    embed: pending.optimisticEmbedView,
    replyTo,
    tag: "chat.bsky.convo.defs#messageView",
    id: Nanoid.nonSecure(),
    rev: "__fake__",
    sentAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
    sender: {tag: "chat.bsky.convo.defs#messageViewSender", did: service.senderUserDid},
  })
  module View = {
    external completed: State.messageInput => State.message = "%identity"
  }
  View.completed(view)
}

@get external itemTag: State.item => string = "type"

let isConvoItemMessage = (item: State.item) =>
  JsValue.isTruthy(item) &&
  switch itemTag(item) {
  | "message" | "deleted-message" | "pending-message" => true
  | _ => false
  }

let getItems = (service: service) => {
  let items = []
  // FlatList inverts: historical insertion order is reversed.
  service.pastMessages->Map.forEach(message =>
    toItem(service, message)->Option.forEach(item => items->Array.unshift(item)->ignore)
  )
  if service.fetchMessageHistoryError->Option.isSome {
    items
    ->Array.unshift(
      State.ItemError({
        key: "historyFailed",
        code: HistoryFailed,
        retry: () => maybeRecoverFromNetworkError(service),
      }),
    )
    ->ignore
  }
  service.newMessages->Map.forEach(message =>
    toItem(service, message)->Option.forEach(item => items->Array.push(item)->ignore)
  )
  service.pendingMessages->Map.forEach(pending => {
    let message = optimisticMessageView(service, pending)
    let failed = service.pendingMessageFailure !== Null.null
    let retry =
      service.pendingMessageFailure === Null.make(#recoverable)
        ? Some(() => maybeRecoverFromNetworkError(service))
        : None
    items
    ->Array.push(
      State.PendingMessage({
        key: pending.id,
        message,
        failed,
        retry,
      }),
    )
    ->ignore
  })
  if service.firehoseError->Option.isSome {
    items
    ->Array.push(
      State.ItemError({
        key: "firehoseFailed",
        code: FirehoseFailed,
        retry: () => service.firehoseError->Option.forEach(error => error.retry()->ignore),
      }),
    )
    ->ignore
  }
  items->Array.filter(item =>
    switch item {
    | Message({message}) | PendingMessage({message}) =>
      !Set.has(service.deletedMessages, message.id)
    | DeletedMessage({message}) => !Set.has(service.deletedMessages, message.id)
    | _ => true
    }
  )
}
