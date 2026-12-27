module Store = ConvoMessageStore
module State = ConvoStateTypes
module Details = ConvoDetailsPolicy
module History = ConvoHistoryPolicy
module Sending = ConvoSendingPolicy
module Client = RescriptAtproto.Client
module Constants = ConvoConstants

type placeholder = {convo: DmLexicon.convo}

type params = {
  convoId: string,
  chatClient: Client.t,
  events: ChatEventBus.t,
  placeholderData?: placeholder,
}

type convoParams = {convoId: string}
type memberParams = {convoId: string, limit: int, cursor: option<string>}
type memberPage = {members: array<ProfileModeration.view>, cursor?: string}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getConvo: Client.method<convoParams, Store.convoResponse> = "getConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getConvoMembers: Client.method<memberParams, memberPage> = "getConvoMembers"

@get external chatDisabled: ProfileModeration.view => option<bool> = "chatDisabled"
@get external actionName: State.action => string = "event"

let status = (phase: Store.phase): State.status =>
  switch phase {
  | Uninitialized => Uninitialized
  | Initializing => Initializing
  | Ready => Ready
  | Backgrounded => Backgrounded
  | Suspended => Suspended
  | Failed(_) => Failed
  | Disabled => Disabled
  }

let startNewHistoryGeneration = (service: Store.service) => {
  service.historyGeneration = service.historyGeneration + 1.0
  service.isFetchingHistory = false
}

let commit = (service: Store.service) => {
  service.snapshot = None
  // Match Array.forEach's initial length and captured array: subscribing or
  // replacing the list during a notification must not extend this delivery.
  let subscribers = service.subscribers
  for index in 0 to subscribers->Array.length - 1 {
    let subscriber = Array.getUnsafe(subscribers, index)
    subscriber()
  }
}

let snapshot = (service: Store.service) =>
  switch service.snapshot {
  | Some(snapshot) => snapshot
  | None =>
    let next = ConvoSnapshot.generate({
      status: status(service.phase),
      convo: service.convo,
      error: switch service.phase {
      | Failed(error) => Some(error)
      | _ => None
      },
      isFetchingHistory: service.isFetchingHistory,
      hasAllHistory: service.oldestRev === Nullable.null,
      methods: {
        deleteMessage: service.deleteMessage,
        sendMessage: service.sendMessage,
        fetchMessageHistory: service.fetchMessageHistory,
        markConvoAccepted: service.markConvoAccepted,
        addReaction: service.addReaction,
        removeReaction: service.removeReaction,
      },
      relatedProfiles: service.relatedProfiles,
      getItems: service.getItems,
    })
    service.snapshot = Some(next)
    next
  }

let fetchMemberList = async (service: Store.service) => {
  // Nonblocking, only populates relatedProfiles (not the displayed member list).
  let cursor = ref(None)
  while true {
    let page = await RetryInterop.networkRetry(2.0, () =>
      Client.call(
        service.chatClient,
        getConvoMembers,
        {convoId: service.convoId, limit: 50, cursor: cursor.contents},
      )
    )
    cursor := page.cursor
    for member of Array.asIterable(page.members) {
      service.relatedProfiles->Map.set(ProfileModeration.did(member), member)
    }
    if !JsValue.isTruthy(cursor.contents) {
      break
    }
  }
  Details.applyProfileShadows(service)
}

// The original keeps one in-flight job but its async public method adopts
// that promise on each call. Preserve both the raw reason and the finally.
let fetchConvo = JsPromise.assimilatedAsync(async (service: Store.service) =>
  switch service.pendingFetchConvo {
  | Some(pending) => pending
  | None =>
    fetchMemberList(service)->ignore
    let run = NativeControl.createPreparedAwaitRecoveryWithOptions(
      (service: Store.service) => service,
      _ => None,
      (_, _) => (),
      service =>
        RetryInterop.networkRetry(2.0, () =>
          Client.call(service.chatClient, getConvo, {convoId: service.convoId})
        ),
      (_, response): Store.convoResponse => {convo: response.convo},
      (_, reason) => JsExn.throw(reason),
      {guardPreparation: false, onFinally: service => service.pendingFetchConvo = None},
    )
    let pending = run(service)
    service.pendingFetchConvo = Some(pending)
    pending
  }
)

let refreshConvo = (service: Store.service) => {
  let run = NativeControl.createPreparedAwaitRecovery(
    (service: Store.service) => service,
    _ => None,
    (_, _) => (),
    service => {
      fetchMemberList(service)->ignore
      fetchConvo(service)
    },
    (service, response) => Details.setConvo(service, response.convo),
    (_, reason) => History.logFailure("failed to refresh convo", reason),
  )
  run(service)
}

let withdrawRequestedPollInterval = (service: Store.service) =>
  service.requestedPollInterval->Option.forEach(cleanup => cleanup())

let requestPollInterval = (service, interval) => {
  withdrawRequestedPollInterval(service)
  service.requestedPollInterval = Some(service.events.requestPollInterval(interval))
}

let cleanupFirehose = (service: Store.service) =>
  service.cleanupFirehoseConnection->Option.forEach(cleanup => cleanup())

let disconnect = service => {
  cleanupFirehose(service)
  withdrawRequestedPollInterval(service)
}

let onFirehoseConnect = (service: Store.service) => {
  service.firehoseError = None
  service.batchRetryPendingMessages()->ignore
  service.resync()->ignore
  commit(service)
}

let onFirehoseError = (service: Store.service, error) => {
  service.firehoseError = error
  commit(service)
}

let onFirehoseGap = (service: Store.service) =>
  switch service.phase {
  | Ready | Backgrounded =>
    service.needsResync = true
    service.resync()->ignore
  | _ => ()
  }

let setupFirehose = (service: Store.service) => {
  cleanupFirehose(service)
  service.cleanupFirehoseConnection = Some(service.events.on(event =>
      switch event {
      | Connect(_) => onFirehoseConnect(service)
      | Error({error}) => onFirehoseError(service, Some(error))
      | Logs({logs}) => ConvoFirehosePolicy.ingest(service, logs)
      | Gap(_) => onFirehoseGap(service)
      }
    , {convoId: Some(service.convoId)}))
}

let maybeRecoverFromNetworkError = (service: Store.service) => {
  switch service.firehoseError {
  | Some(error) =>
    error.retry()
    service.firehoseError = None
    commit(service)
  | None => service.batchRetryPendingMessages()->ignore
  }
  service.fetchMessageHistoryError->Option.forEach(error => {
    error.retry()
    service.fetchMessageHistoryError = None
    commit(service)
  })
  service.resync()->ignore
}

let rec dispatch = (service: Store.service, action: State.action) => {
  let prev = status(service.phase)
  switch (service.phase, action) {
  | (Uninitialized, Init(_)) =>
    service.phase = Initializing
    setup(service)->ignore
    setupFirehose(service)
    requestPollInterval(service, Constants.\"ACTIVE_POLL_INTERVAL")
  | (Initializing, ReadyAction(_)) =>
    service.phase = Ready
    service.fetchMessageHistory()->ignore
  | (Initializing, Background(_)) =>
    service.phase = Backgrounded
    service.fetchMessageHistory()->ignore
    requestPollInterval(service, Constants.\"BACKGROUND_POLL_INTERVAL")
  | (Initializing | Ready | Backgrounded, Suspend(_)) =>
    service.phase = Suspended
    disconnect(service)
  | (Initializing | Ready | Backgrounded, Failure({payload})) =>
    service.phase = Failed(payload)
    disconnect(service)
  | (Initializing, Disable(_)) =>
    service.phase = Disabled
    service.fetchMessageHistory()->ignore
    disconnect(service)
  | (Ready, Resume(_)) =>
    refreshConvo(service)->ignore
    requestPollInterval(service, Constants.\"ACTIVE_POLL_INTERVAL")
  | (Ready, Background(_)) =>
    service.phase = Backgrounded
    requestPollInterval(service, Constants.\"BACKGROUND_POLL_INTERVAL")
  | (Ready | Backgrounded, Disable(_)) =>
    service.phase = Disabled
    disconnect(service)
  | (Backgrounded, Resume(_)) =>
    // The bus replays retained logs or reports a gap; backgrounding alone
    // doesn't require discarding existing contiguous history.
    switch service.convo {
    | Some(_) =>
      service.phase = Ready
      refreshConvo(service)->ignore
      maybeRecoverFromNetworkError(service)
    | None =>
      service.phase = Initializing
      setup(service)->ignore
    }
    requestPollInterval(service, Constants.\"ACTIVE_POLL_INTERVAL")
  | (Suspended | Failed(_), Init(_) | Resume(_)) => reset(service)
  | (Suspended | Failed(_), Failure({payload})) => service.phase = Failed(payload)
  | (Suspended | Failed(_), Disable(_)) => service.phase = Disabled
  | (Failed(_), Suspend(_)) => service.phase = Suspended
  | _ => ()
  }
  History.debug(
    History.logger,
    `dispatch '${actionName(action)}'`,
    {"id": service.id, "prev": prev, "next": status(service.phase)},
  )
  commit(service)
}

and reset = service => {
  service.convo = None
  service.snapshot = None
  service.phase = Uninitialized
  service.oldestRev = Nullable.undefined
  service.latestRev = None
  service.pastMessages = Map.make()
  service.newMessages = Map.make()
  service.pendingMessages = Map.make()
  service.deletedMessages = Set.make()
  service.relatedProfiles = Map.make()

  // The suspended service missed shadow updates; trust the fresh fetch.
  service.profileShadows = Map.make()
  service.pendingMessageFailure = Null.null
  service.fetchMessageHistoryError = None
  service.firehoseError = None
  service.needsResync = false
  startNewHistoryGeneration(service)
  dispatch(service, Init({}))
}

and setup = service => {
  let run = NativeControl.createPreparedAwaitRecovery(
    (service: Store.service) => service,
    _ => None,
    (_, _) => (),
    fetchConvo,
    (service, response) => {
      Details.setConvo(service, response.convo)
      switch service.convo {
      | None => JsError.throwWithMessage("could not find convo")
      | Some(convo) =>
        switch convo.members->Array.find(member =>
          ProfileModeration.did(member) === service.senderUserDid
        ) {
        | None => JsError.throwWithMessage("could not find self in convo")
        | Some(self) =>
          dispatch(service, JsValue.isTruthy(chatDisabled(self)) ? Disable({}) : ReadyAction({}))
        }
      }
    },
    (service, reason) => {
      History.logFailure("setup failed", reason)
      dispatch(
        service,
        Failure({payload: {exception_: reason, code: InitFailed, retry: () => reset(service)}}),
      )
      commit(service)
    },
  )
  run(service)
}

let subscribe = (service: Store.service, subscriber) => {
  if service.subscribers->Array.length === 0 {
    service.cleanupProfileShadowListener = Some(
      ProfileShadow.listenProfileShadowUpdate(({did, shadow}) =>
        Details.mergeProfileShadow(service, did, shadow)
      ),
    )
    dispatch(service, Init({}))
  }
  service.subscribers->Array.push(subscriber)->ignore
  () => {
    service.subscribers = service.subscribers->Array.filter(current => current !== subscriber)
    if service.subscribers->Array.length === 0 {
      service.cleanupProfileShadowListener->Option.forEach(cleanup => cleanup())
      service.cleanupProfileShadowListener = None
      dispatch(service, Suspend({}))
    }
  }
}

let on = (service: Store.service, handler) => {
  EventEmitter3.addListener(service.emitter, "event", handler)->ignore
  () => EventEmitter3.removeListener(service.emitter, "event", handler)->ignore
}

let make = ({convoId, chatClient, events, ?placeholderData}: params): Store.service => {
  let id = Nanoid.nonSecureWithSize(3)
  let senderUserDid = Client.assertDid(chatClient)
  // This long-lived external store requires stable method references and
  // mutable independent request state. Lifecycle itself is a tagged phase.
  let rec service: Store.service = {
    id,
    senderUserDid,
    sender: None,
    recipients: None,
    convoId,
    chatClient,
    events,
    convo: None,
    phase: Uninitialized,
    snapshot: None,
    profileShadows: Map.make(),
    emitter: EventEmitter3.make(),
    isProcessingPendingMessages: false,
    oldestRev: Nullable.undefined,
    latestRev: None,
    pastMessages: Map.make(),
    newMessages: Map.make(),
    pendingMessages: Map.make(),
    deletedMessages: Set.make(),
    relatedProfiles: Map.make(),
    updatesDuringResync: None,
    historyGeneration: 0.0,
    isFetchingHistory: false,
    needsResync: false,
    isResyncing: false,
    pendingMessageFailure: Null.null,
    fetchMessageHistoryError: None,
    firehoseError: None,
    pendingFetchConvo: None,
    requestedPollInterval: None,
    cleanupFirehoseConnection: None,
    subscribers: [],
    cleanupProfileShadowListener: None,
    commit: () => commit(service),
    getSnapshot: () => snapshot(service),
    subscribe: subscriber => subscribe(service, subscriber),
    dispatch: action => dispatch(service, action),
    updateClient: client => service.chatClient = client,
    init: () => dispatch(service, Init({})),
    resume: () => dispatch(service, Resume({})),
    background: () => dispatch(service, Background({})),
    suspend: () => dispatch(service, Suspend({})),
    on: handler => on(service, handler),
    getItems: () => Store.getItems(service),
    fetchConvo: () => fetchConvo(service),
    refreshConvo: () => refreshConvo(service),
    fetchMemberList: () => fetchMemberList(service),
    fetchMessageHistory: async () => await History.fetchHistory(service),
    resync: async () => await History.resync(service),
    startNewHistoryGeneration: () => startNewHistoryGeneration(service),
    maybeRecoverFromNetworkError: () => maybeRecoverFromNetworkError(service),
    onFirehoseConnect: () => onFirehoseConnect(service),
    onFirehoseError: error => onFirehoseError(service, error),
    onFirehoseGap: () => onFirehoseGap(service),
    ingestFirehose: logs => ConvoFirehosePolicy.ingest(service, logs),
    sendMessage: (message, embed, reply) => Sending.queueMessage(service, message, embed, reply),
    processPendingMessages: async () => await Sending.processPendingMessages(service),
    batchRetryPendingMessages: async () => await Sending.batchRetryPendingMessages(service),
    deleteMessage: async id => await Sending.deleteMessage(service, id),
    addReaction: async (id, emoji) => await ConvoReactionPolicy.addReaction(service, id, emoji),
    removeReaction: async (id, emoji) =>
      await ConvoReactionPolicy.removeReaction(service, id, emoji),
    markConvoAccepted: () => Details.markConvoAccepted(service),
    updateMuted: muted => Details.updateMuted(service, muted),
    updateGroupName: name => Details.updateGroupName(service, name),
    updateGroupMembers: (members, count) => Details.updateGroupMembers(service, members, count),
    updateJoinLink: link => Details.updateJoinLink(service, link),
    updateLockStatus: (lock, override) => Details.updateLockStatus(service, lock, override),
    mergeProfileShadow: (did, shadow) => Details.mergeProfileShadow(service, did, shadow),
    applyProfileShadows: () => Details.applyProfileShadows(service),
  }
  placeholderData->Option.forEach(data => Details.setConvo(service, data.convo))
  service
}

// Remaining TypeScript callers may use `new Convo(params)`. The ordinary
// compiled constructor function returns the actual typed service object.
let \"Convo" = make
let isConvoItemMessage = Store.isConvoItemMessage
