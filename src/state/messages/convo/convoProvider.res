module State = ConvoStateTypes

// Transitional binding to the existing conversation service while its policies
// and state machine are ported in subsequent chapters. The service methods
// used by useSyncExternalStore are already bound by the constructor.
type agent
type placeholder = {convo: DmLexicon.convo}

type params = {
  convoId: string,
  chatClient: RescriptAtproto.Client.t,
  events: ChatEventBus.t,
  placeholderData: option<placeholder>,
}

@module("#/state/messages/convo/agent") @new external createAgent: params => agent = "Convo"
@get external subscribe: agent => (unit => unit) => unit => unit = "subscribe"
@get external getSnapshot: agent => unit => State.t = "getSnapshot"
@send external updateClient: (agent, RescriptAtproto.Client.t) => unit = "updateClient"
@send external resume: agent => unit = "resume"
@send external background: agent => unit = "background"
@send external on: (agent, State.event => unit) => unit => unit = "on"
@get external currentConvo: agent => option<Util.convoWithDetails> = "convo"
@send external updateMuted: (agent, bool) => unit = "updateMuted"
@send external updateGroupName: (agent, string) => unit = "updateGroupName"

@send
external updateGroupMembers: (agent, array<ProfileModeration.view>, float) => unit =
  "updateGroupMembers"

@send external updateJoinLink: (agent, option<GroupChatQueryTypes.link>) => unit = "updateJoinLink"
@send external updateLockStatus: (agent, string, bool) => unit = "updateLockStatus"
@module("#/lib/appState") external useAppState: unit => string = "useAppState"
@get external muted: DmLexicon.convo => bool = "muted"

type groupDetails = {
  name: string,
  joinLink?: GroupChatQueryTypes.link,
  lockStatus: string,
  lockStatusModerationOverride: bool,
  memberCount: float,
}

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupSchema: LexiconBindings.schema<groupDetails> = "groupConvo"

@get external groupDetails: Util.convoWithDetails => groupDetails = "details"

let membersChanged = (a: array<ProfileModeration.view>, b: array<ProfileModeration.view>) => {
  if a->Array.length !== b->Array.length {
    true
  } else {
    let dids = a->Array.map(ProfileModeration.did)->Set.fromArray
    b->Array.some(member => !Set.has(dids, ProfileModeration.did(member)))
  }
}

let updateConvoFromCache = (agent, data: DmLexicon.convo) => {
  switch currentConvo(agent) {
  | Some(convo) if muted(data) !== muted(convo.view) => updateMuted(agent, muted(data))
  | _ => ()
  }
  switch (LexiconBindings.asType(groupSchema, data.kind), currentConvo(agent)) {
  | (Nullable.Value(group), Some(convo)) if convo.kind === #group =>
    if group.name !== groupDetails(convo).name {
      updateGroupName(agent, group.name)
    }
    let details = currentConvo(agent)->Option.getUnsafe->groupDetails
    if group.joinLink !== details.joinLink {
      updateJoinLink(agent, group.joinLink)
    }
    let details = currentConvo(agent)->Option.getUnsafe->groupDetails
    if (
      group.lockStatus !== details.lockStatus ||
        group.lockStatusModerationOverride !== details.lockStatusModerationOverride
    ) {
      updateLockStatus(agent, group.lockStatus, group.lockStatusModerationOverride)
    }
  | _ => ()
  }
  // Re-read the service after earlier updates: commit notifies subscribers.
  switch (LexiconBindings.asType(groupSchema, data.kind), currentConvo(agent)) {
  | (Nullable.Value(group), Some(convo)) if convo.kind === #group =>
    if (
      membersChanged(data.members, convo.members) ||
      group.memberCount !== groupDetails(convo).memberCount
    ) {
      updateGroupMembers(agent, data.members, group.memberCount)
    }
  | _ => ()
  }
}

let context: React.Context.t<Null.t<State.t>> = React.createContext(Null.null)
ReactState.setContextDisplayName(context, "ChatContext")

let useConvo = () =>
  switch React.useContext(context) {
  | Null.Value(state) => state
  | Null.Null => JsError.throwWithMessage("useConvo must be used within a ConvoProvider")
  }

let useConvoActive = () =>
  switch State.asActive(useConvo()) {
  | Some(active) => active
  | None =>
    JsError.throwWithMessage("useConvoActive must only be rendered when the Convo is ready.")
  }

let isConvoActive = ConvoActive.isConvoActive

module ContextProvider = {
  let make = React.Context.provider(context)
}

type props = {children: React.element, convoId: string}

@react.componentWithProps
let \"ConvoProvider" = ({children, convoId}: props) => {
  let queryClient = ReactQuery.useQueryClient()
  let chatClient = ListQueryContext.useChatClient()
  let events = ChatEventBus.useMessagesEventBus()
  let (agent, _) = React.useState(() => {
    let placeholderData = ReactQuery.getQueryData(
      queryClient,
      ConversationQueries.\"RQKEY"(convoId),
    )
    createAgent({
      convoId,
      chatClient,
      events,
      placeholderData: placeholderData->Nullable.toOption->Option.map(convo => {convo: convo}),
    })
  })
  let service = React.useSyncExternalStore(
    ~subscribe=subscribe(agent),
    ~getSnapshot=getSnapshot(agent),
  )
  let markAsRead = ConversationQueries.useMarkAsReadMutation().mutate
  React.useEffect2(() => {
    updateClient(agent, chatClient)
    None
  }, (agent, chatClient))
  let isActive = useAppState() === "active"
  ReactNavigation.useFocusEffectOptionalCleanup(React.useCallback4(() => {
      if isActive {
        resume(agent)
        markAsRead({convoId: convoId})
        Some(
          () => {
            background(agent)
            markAsRead({convoId: convoId})
          },
        )
      } else {
        None
      }
    }, (isActive, agent, convoId, markAsRead)))
  React.useEffect2(() => Some(
    on(agent, event =>
      switch event {
      | InvalidateBlockState({accountDids}) =>
        for did of Array.asIterable(accountDids) {
          ReactQuery.invalidateQueries(
            queryClient,
            {queryKey: ListQueryContext.profileKey(did)},
          )->ignore
        }
        ReactQuery.invalidateQueries(
          queryClient,
          {queryKey: [ConversationListCore.rootKey]},
        )->ignore
      }
    ),
  ), (agent, queryClient))
  React.useEffect3(() => Some(
    ReactQuery.subscribeCache(ReactQuery.getQueryCache(queryClient), event => {
      if event.cacheEventType === "updated" {
        let key = ReactQuery.queryKey(event.cacheEventQuery)
        if (
          JsArray.getNullable(key, 0) ===
            Nullable.make(JsValue.toUnknown(ConversationQueries.\"RQKEY_ROOT")) &&
            JsArray.getNullable(key, 1) === Nullable.make(JsValue.toUnknown(convoId))
        ) {
          switch ReactQuery.queryState(event.cacheEventQuery).cacheData {
          | Nullable.Value(data) => updateConvoFromCache(agent, data)
          | _ => ()
          }
        }
      }
    }),
  ), (agent, convoId, queryClient))
  <ContextProvider value={Null.make(service)}>{children}</ContextProvider>
}
