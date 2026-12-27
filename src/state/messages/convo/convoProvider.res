module State = ConvoStateTypes

@module("#/lib/appState") external useAppState: unit => string = "useAppState"
@get external muted: DmLexicon.convo => bool = "muted"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupSchema: LexiconBindings.schema<State.groupDetails> = "groupConvo"

@get external groupDetails: Util.convoWithDetails => State.groupDetails = "details"

let membersChanged = (a: array<ProfileModeration.view>, b: array<ProfileModeration.view>) => {
  if a->Array.length !== b->Array.length {
    true
  } else {
    let dids = a->Array.map(ProfileModeration.did)->Set.fromArray
    b->Array.some(member => !Set.has(dids, ProfileModeration.did(member)))
  }
}

let updateConvoFromCache = (agent: ConvoMessageStore.service, data: DmLexicon.convo) => {
  switch agent.convo {
  | Some(convo) if muted(data) !== muted(convo.view) => agent.updateMuted(muted(data))
  | _ => ()
  }
  switch (LexiconBindings.asType(groupSchema, data.kind), agent.convo) {
  | (Nullable.Value(group), Some(convo)) if convo.kind === #group =>
    if group.name !== groupDetails(convo).name {
      agent.updateGroupName(group.name)
    }
    let details = agent.convo->Option.getUnsafe->groupDetails
    if group.joinLink !== details.joinLink {
      agent.updateJoinLink(group.joinLink)
    }
    let details = agent.convo->Option.getUnsafe->groupDetails
    if (
      group.lockStatus !== details.lockStatus ||
        group.lockStatusModerationOverride !== details.lockStatusModerationOverride
    ) {
      agent.updateLockStatus(group.lockStatus, group.lockStatusModerationOverride)
    }
  | _ => ()
  }
  // Re-read the service after earlier updates: commit notifies subscribers.
  switch (LexiconBindings.asType(groupSchema, data.kind), agent.convo) {
  | (Nullable.Value(group), Some(convo)) if convo.kind === #group =>
    if (
      membersChanged(data.members, convo.members) ||
      group.memberCount !== groupDetails(convo).memberCount
    ) {
      agent.updateGroupMembers(data.members, group.memberCount)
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
    ConvoAgent.make({
      convoId,
      chatClient,
      events,
      placeholderData: ?(
        placeholderData->Nullable.toOption->Option.map(convo => {ConvoAgent.convo: convo})
      ),
    })
  })
  let service = React.useSyncExternalStore(
    ~subscribe=agent.subscribe,
    ~getSnapshot=agent.getSnapshot,
  )
  let markAsRead = ConversationQueries.useMarkAsReadMutation().mutate
  React.useEffect2(() => {
    agent.updateClient(chatClient)
    None
  }, (agent, chatClient))
  let isActive = useAppState() === "active"
  ReactNavigation.useFocusEffectOptionalCleanup(React.useCallback4(() => {
      if isActive {
        agent.resume()
        markAsRead({convoId: convoId})
        Some(
          () => {
            agent.background()
            markAsRead({convoId: convoId})
          },
        )
      } else {
        None
      }
    }, (isActive, agent, convoId, markAsRead)))
  React.useEffect2(() => Some(
    agent.on(event =>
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

let make = \"ConvoProvider"
