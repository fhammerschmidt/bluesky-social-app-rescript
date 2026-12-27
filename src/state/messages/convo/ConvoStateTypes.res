type status =
  | @as("uninitialized") Uninitialized
  | @as("initializing") Initializing
  | @as("ready") Ready
  | @as("error") Failed
  | @as("backgrounded") Backgrounded
  | @as("suspended") Suspended
  | @as("disabled") Disabled

let \"ConvoStatus" = {
  "Uninitialized": Uninitialized,
  "Initializing": Initializing,
  "Ready": Ready,
  "Error": Failed,
  "Backgrounded": Backgrounded,
  "Suspended": Suspended,
  "Disabled": Disabled,
}

type itemError =
  | @as("firehoseFailed") FirehoseFailed
  | @as("historyFailed") HistoryFailed

let \"ConvoItemError" = {
  "FirehoseFailed": FirehoseFailed,
  "HistoryFailed": HistoryFailed,
}

type errorCode = | @as("initFailed") InitFailed

let \"ConvoErrorCode" = {
  "InitFailed": InitFailed,
}

// The setup failure stores the actual raw rejection, including undefined.
type error = {
  @as("exception") exception_: JsPromise.reason,
  code: errorCode,
  retry: unit => unit,
}

@tag("event")
type action =
  | @as("init") Init({})
  | @as("ready") ReadyAction({})
  | @as("resume") Resume({})
  | @as("background") Background({})
  | @as("suspend") Suspend({})
  | @as("error") Failure({payload: error})
  | @as("disable") Disable({})

let \"ConvoDispatchEvent" = {
  "Init": "init",
  "Ready": "ready",
  "Resume": "resume",
  "Background": "background",
  "Suspend": "suspend",
  "Error": "error",
  "Disable": "disable",
}

// Lexicon records are open at the SDK boundary, notably forward-compatible
// embed and reply unions. Their object identity is retained.
type message = {
  @as("$type") tag?: string,
  id: string,
  rev: string,
  text: string,
  embed?: unknown,
  facets?: array<SdkRichText.facet>,
  sender: DmLexicon.sender,
  sentAt: string,
  replyTo?: unknown,
  reactions?: array<DmLexicon.reaction>,
}

type deletedMessage = {
  @as("$type") tag?: string,
  id: string,
  rev: string,
  sender: DmLexicon.sender,
  sentAt: string,
}

type systemMessage = {
  @as("$type") tag?: string,
  id: string,
  rev: string,
  data: unknown,
  sentAt: string,
}

type replyRef = {messageId: string}

type messageInput = {
  text: string,
  embed?: unknown,
  facets?: array<SdkRichText.facet>,
  replyTo?: replyRef,
}

@tag("type")
type messageItem =
  | @as("message") Message({key: string, message: message})
  | @as("pending-message")
  PendingMessage({key: string, message: message, failed: bool, retry: option<unit => unit>})

@tag("type")
type deletedItem = | @as("deleted-message") DeletedMessage({key: string, message: deletedMessage})

@tag("type")
type systemItem = | @as("system-message") SystemMessage({key: string, message: systemMessage})

@tag("type")
type failureItem = | @as("error") ItemError({code: itemError, key: string, retry?: unit => unit})

@tag("type")
type item = | ...messageItem | ...deletedItem | ...systemItem | ...failureItem

// The optimistic embed argument is closed, unlike the SDK's forward-compatible
// received message embed. Its nested record/preview is still an open SDK union.
@tag("$type")
type optimisticEmbed =
  | @as("app.bsky.embed.record#view") RecordEmbed({record: unknown})
  | @as("chat.bsky.embed.joinLink#view") JoinLinkEmbed({joinLinkPreview: unknown})

type sendMessage = (messageInput, option<optimisticEmbed>, option<message>) => unit

type methods = {
  deleteMessage: string => promise<unit>,
  sendMessage: sendMessage,
  fetchMessageHistory: unit => promise<unit>,
  markConvoAccepted: unit => unit,
  addReaction: (string, string) => promise<unit>,
  removeReaction: (string, string) => promise<unit>,
}

@tag("status")
type t =
  | @as("uninitialized")
  UninitializedState({
      items: array<item>,
      convo: option<Util.convoWithDetails>,
      error: option<error>,
      isFetchingHistory: bool,
      hasAllHistory: bool,
      deleteMessage: option<string => promise<unit>>,
      sendMessage: option<sendMessage>,
      fetchMessageHistory: option<unit => promise<unit>>,
      markConvoAccepted: option<unit => unit>,
      addReaction: option<(string, string) => promise<unit>>,
      removeReaction: option<(string, string) => promise<unit>>,
    })
  | @as("initializing")
  InitializingState({
      items: array<item>,
      convo: option<Util.convoWithDetails>,
      error: option<error>,
      isFetchingHistory: bool,
      hasAllHistory: bool,
      deleteMessage: option<string => promise<unit>>,
      sendMessage: option<sendMessage>,
      fetchMessageHistory: option<unit => promise<unit>>,
      markConvoAccepted: option<unit => unit>,
      addReaction: option<(string, string) => promise<unit>>,
      removeReaction: option<(string, string) => promise<unit>>,
    })
  | @as("ready")
  ReadyState({
      items: array<item>,
      convo: Util.convoWithDetails,
      relatedProfiles: Map.t<string, ProfileModeration.view>,
      error: option<error>,
      isFetchingHistory: bool,
      hasAllHistory: bool,
      deleteMessage: string => promise<unit>,
      sendMessage: sendMessage,
      fetchMessageHistory: unit => promise<unit>,
      markConvoAccepted: unit => unit,
      addReaction: (string, string) => promise<unit>,
      removeReaction: (string, string) => promise<unit>,
    })
  | @as("error")
  ErrorState({
      items: array<item>,
      convo: option<Util.convoWithDetails>,
      error: error,
      isFetchingHistory: bool,
      hasAllHistory: bool,
      deleteMessage: option<string => promise<unit>>,
      sendMessage: option<sendMessage>,
      fetchMessageHistory: option<unit => promise<unit>>,
      markConvoAccepted: option<unit => unit>,
      addReaction: option<(string, string) => promise<unit>>,
      removeReaction: option<(string, string) => promise<unit>>,
    })
  | @as("backgrounded")
  BackgroundedState({
      items: array<item>,
      convo: Util.convoWithDetails,
      relatedProfiles: Map.t<string, ProfileModeration.view>,
      error: option<error>,
      isFetchingHistory: bool,
      hasAllHistory: bool,
      deleteMessage: string => promise<unit>,
      sendMessage: sendMessage,
      fetchMessageHistory: unit => promise<unit>,
      markConvoAccepted: unit => unit,
      addReaction: (string, string) => promise<unit>,
      removeReaction: (string, string) => promise<unit>,
    })
  | @as("suspended")
  SuspendedState({
      items: array<item>,
      convo: Util.convoWithDetails,
      relatedProfiles: Map.t<string, ProfileModeration.view>,
      error: option<error>,
      isFetchingHistory: bool,
      hasAllHistory: bool,
      deleteMessage: string => promise<unit>,
      sendMessage: sendMessage,
      fetchMessageHistory: unit => promise<unit>,
      markConvoAccepted: unit => unit,
      addReaction: (string, string) => promise<unit>,
      removeReaction: (string, string) => promise<unit>,
    })
  | @as("disabled")
  DisabledState({
      items: array<item>,
      convo: Util.convoWithDetails,
      relatedProfiles: Map.t<string, ProfileModeration.view>,
      error: option<error>,
      isFetchingHistory: bool,
      hasAllHistory: bool,
      deleteMessage: string => promise<unit>,
      sendMessage: sendMessage,
      fetchMessageHistory: unit => promise<unit>,
      markConvoAccepted: unit => unit,
      addReaction: (string, string) => promise<unit>,
      removeReaction: (string, string) => promise<unit>,
    })

@tag("type")
type event = | @as("invalidate-block-state") InvalidateBlockState({accountDids: array<string>})

// Active states share the same fields and carry one of these four status tags.
// This narrow view preserves the snapshot object itself, including its methods
// and map references. Inline record payloads cannot escape via :> on this
// compiler, so only expose this projection after the exhaustive state check.
type activeStatus = [#ready | #backgrounded | #suspended | #disabled]

type activeState = {
  ...methods,
  status: activeStatus,
  items: array<item>,
  convo: Util.convoWithDetails,
  relatedProfiles: Map.t<string, ProfileModeration.view>,
  error: option<error>,
  isFetchingHistory: bool,
  hasAllHistory: bool,
}

// The remaining TS callers use this as a runtime guard; validate the raw tag
// positively before narrowing it rather than accepting an unknown default tag.
@get external statusTag: t => string = "status"

let isActive = state =>
  switch statusTag(state) {
  | "ready" | "backgrounded" | "suspended" | "disabled" => true
  | _ => false
  }

let asActive = state => {
  module View = {
    external narrow: t => activeState = "%identity"
  }
  isActive(state) ? Some(View.narrow(state)) : None
}

type groupDetails = {
  createdAt: string,
  name: string,
  joinLink?: GroupChatQueryTypes.link,
  lockStatus: string,
  lockStatusModerationOverride: bool,
  memberCount: float,
}
