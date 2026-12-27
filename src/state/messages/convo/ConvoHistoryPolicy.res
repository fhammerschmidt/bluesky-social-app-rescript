module Store = ConvoMessageStore
module Client = RescriptAtproto.Client
module State = ConvoStateTypes

// These are bound/ordinary methods on the existing service. Its class remains
// the lifecycle owner until the remaining sending and setup policies land.
@send external fetchAgain: Store.service => promise<unit> = "fetchMessageHistory"
@send external refreshConvo: Store.service => promise<unit> = "refreshConvo"
@send external startNewHistoryGeneration: Store.service => unit = "startNewHistoryGeneration"
@send external resyncAgain: Store.service => promise<unit> = "resync"

type logger
@module("#/logger") @scope(("Logger", "Context")) external logContext: string = "ConversationAgent"
@module("#/logger") @scope("Logger") external createLogger: string => logger = "create"
@send external debug: (logger, string, 'data) => unit = "debug"
@send external error: (logger, string, 'data) => unit = "error"
@send external warn: (logger, string, 'data) => unit = "warn"
@send external debugMessage: (logger, string) => unit = "debug"

@module("#/lib/strings/errors")
external isErrorMaybeAppPasswordPermissions: JsPromise.reason => bool =
  "isErrorMaybeAppPasswordPermissions"

let logger = createLogger(logContext)

type page = {
  cursor: Nullable.t<string>,
  messages: array<unknown>,
  relatedProfiles: Nullable.t<array<ProfileModeration.view>>,
}

type historyParams = {cursor: Nullable.t<string>, convoId: string, limit: int}
type latestParams = {convoId: string, limit: int}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getMessages: Client.method<historyParams, page> = "getMessages"

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getLatestMessages: Client.method<latestParams, page> = "getMessages"

let applyProfiles = (service: Store.service, profiles) =>
  switch profiles {
  | Nullable.Value(profiles) =>
    for profile of Array.asIterable(profiles) {
      service.relatedProfiles->Map.set(ProfileModeration.did(profile), profile)
    }
    Store.applyProfileShadows(service)
  | _ => ()
  }

let updateCursor = (service: Store.service, cursor) =>
  service.oldestRev =
    switch cursor {
    | Nullable.Value(cursor) => Nullable.make(cursor)
    | _ => Nullable.null
    }

let logFailure = (message, reason) => {
  if (
    !NetworkError.isNetworkError(JsValue.toUnknown(reason)) &&
    !isErrorMaybeAppPasswordPermissions(reason)
  ) {
    error(logger, message, {"safeMessage": JsPromise.rawMessage(reason)})
  }
}

let fetchHistory = (service: Store.service) => {
  debug(logger, "fetch message history", dict{})

  // null means exhausted; undefined means no history request yet.
  if (
    service.oldestRev === Nullable.null ||
    service.isFetchingHistory ||
    service.fetchMessageHistoryError->Option.isSome
  ) {
    Promise.resolve()
  } else {
    let generation = service.historyGeneration
    let run = NativeControl.createAwaitFinallyGuardWithSuccess(
      () => (),
      () => {
        service.isFetchingHistory = true
        Store.commit(service)
        let nextCursor = service.oldestRev
        RetryInterop.networkRetry(2.0, () =>
          Client.call(
            service.chatClient,
            getMessages,
            {
              cursor: nextCursor,
              convoId: service.convoId,
              limit: ConvoConstants.\"HISTORY_PAGE_SIZE",
            },
          )
        )
      },
      reason => {
        logFailure("failed to fetch message history", reason)
        if generation === service.historyGeneration {
          service.fetchMessageHistoryError = Some({retry: () => fetchAgain(service)->ignore})
        }
      },
      () => {
        if generation === service.historyGeneration {
          service.isFetchingHistory = false
        }
        Store.commit(service)
      },
      page => {
        // A replaced history generation no longer joins up with this page.
        if generation === service.historyGeneration {
          // Short pages can still have a cursor when server-side deletions
          // removed rows. Only the server cursor tells us history is exhausted.
          updateCursor(service, page.cursor)
          applyProfiles(service, page.relatedProfiles)
          for raw of Array.asIterable(page.messages) {
            switch Store.narrowStored(raw) {
            | Some(message) =>
              if service.newMessages->Map.has(message.id) {
                service.newMessages->Map.delete(message.id)->ignore
              }
              service.pastMessages->Map.set(message.id, message)
            | None => ()
            }
          }
        }
      },
    )
    run()
  }
}

let resync = (service: Store.service) => {
  if !service.needsResync || service.isResyncing {
    Promise.resolve()
  } else {
    service.isResyncing = true

    // Another gap during this request can cause a second resync.
    service.needsResync = false
    let updates = Map.make()
    service.updatesDuringResync = Some(updates)
    let generation = service.historyGeneration
    let staleMessageIds = Set.make()
    for id of service.newMessages->Map.keys->IteratorObject.asIterable {
      staleMessageIds->Set.add(id)
    }
    refreshConvo(service)->ignore
    let succeeded = ref(false)
    let run = NativeControl.createAwaitFinallyGuardWithSuccess(
      () => (),
      () =>
        RetryInterop.networkRetry(2.0, () =>
          Client.call(
            service.chatClient,
            getLatestMessages,
            {
              convoId: service.convoId,
              limit: ConvoConstants.\"HISTORY_PAGE_SIZE",
            },
          )
        ),
      reason => {
        logFailure("failed to resync messages", reason)
        if generation === service.historyGeneration {
          service.needsResync = true
        }
      },
      () => {
        service.isResyncing = false
        service.updatesDuringResync = None

        // The original starts another request only after a successful merge
        // and cleanup. A failure or superseded generation waits for recovery.
        if succeeded.contents && service.needsResync {
          resyncAgain(service)->ignore
        }
      },
      page => {
        if generation === service.historyGeneration {
          startNewHistoryGeneration(service)
          updateCursor(service, page.cursor)
          service.fetchMessageHistoryError = None
          applyProfiles(service, page.relatedProfiles)
          service.pastMessages = Map.make()
          for raw of Array.asIterable(page.messages) {
            switch Store.narrowStored(raw) {
            | Some(message) => service.pastMessages->Map.set(message.id, message)
            | None => ()
            }
          }
          for id of service.newMessages->Map.keys->IteratorObject.asIterable {
            if staleMessageIds->Set.has(id) || service.pastMessages->Map.has(id) {
              service.newMessages->Map.delete(id)->ignore
            }
          }
          for entry of updates->Map.entries->IteratorObject.asIterable {
            let (id, update) = entry
            switch update {
            | Null.Null =>
              service.pastMessages->Map.delete(id)->ignore
              service.newMessages->Map.delete(id)->ignore
            | Null.Value(message) =>
              let stored = (message :> Store.stored)
              if service.pastMessages->Map.has(id) {
                service.pastMessages->Map.set(id, stored)
              }
              if service.newMessages->Map.has(id) {
                service.newMessages->Map.set(id, stored)
              }
            }
          }
          Store.commit(service)
          succeeded := true
        }
      },
    )
    run()
  }
}
