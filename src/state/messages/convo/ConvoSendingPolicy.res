module Store = ConvoMessageStore
module State = ConvoStateTypes
module Client = RescriptAtproto.Client
module Log = ConvoHistoryPolicy
module Xrpc = RescriptAtproto.XrpcError

@get external convoStatus: DmLexicon.convo => string = "status"
@send external processPending: Store.service => promise<unit> = "processPendingMessages"
@send external dispatch: (Store.service, State.action) => unit = "dispatch"

type sendParams = {convoId: string, message: State.messageInput}
type batchParams = {items: array<sendParams>}
type batchResponse = {items: array<State.message>}
type deleteParams = {convoId: string, messageId: string}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external sendMessage: Client.method<sendParams, State.message> = "sendMessage"

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external sendMessageBatch: Client.method<batchParams, batchResponse> = "sendMessageBatch"

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external deleteMessageForSelf: Client.method<deleteParams, unknown> = "deleteMessageForSelf"

let queueMessage = (
  service: Store.service,
  message: State.messageInput,
  optimisticEmbedView,
  optimisticReplyTo,
) => {
  // Empty messages without an embed have no purpose in the current UI.
  if message.text->String.trim !== "" || JsValue.isTruthy(message.embed) {
    Log.debug(Log.logger, "send message", dict{})
    let id = Nanoid.nonSecure()
    service.pendingMessageFailure = Null.null
    service.pendingMessages->Map.set(id, {id, message, ?optimisticEmbedView, ?optimisticReplyTo})
    switch service.convo {
    | Some(convo) if convoStatus(convo.view) === "request" =>
      ConvoDetailsPolicy.updateConvo(service, {status: #accepted})
    | _ => ()
    }
    Store.commit(service)
    if !service.isProcessingPendingMessages && !JsValue.isTruthy(service.pendingMessageFailure) {
      processPending(service)->ignore
    }
  }
}

let handleSendMessageFailure = (service: Store.service, reason) => {
  switch Xrpc.fromRaw(JsValue.toUnknown(reason)) {
  | Response(response) =>
    if ConvoConstants.\"NETWORK_FAILURE_STATUSES"->Array.includes(Xrpc.status(response)) {
      service.pendingMessageFailure = Null.make(#recoverable)
    } else {
      service.pendingMessageFailure = Null.make(#unrecoverable)
      switch Xrpc.message(response) {
      | "block between recipient and sender" =>
        let accountDids = [service.senderUserDid]
        accountDids
        ->JsArray.pushSpread(service.recipients->Option.getUnsafe->Array.map(ProfileModeration.did))
        ->ignore
        EventEmitter3.emit(
          service.emitter,
          "event",
          State.InvalidateBlockState({accountDids: accountDids}),
        )->ignore
      | "Account is disabled" => dispatch(service, Disable({}))
      | "Convo not found"
      | "Account does not exist"
      | "recipient does not exist"
      | "recipient requires incoming messages to come from someone they follow"
      | "recipient has disabled incoming messages" => ()
      | _ =>
        if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
          Log.warn(
            Log.logger,
            "handleSendMessageFailure could not handle error",
            {"status": Xrpc.status(response), "message": Xrpc.message(response)},
          )
        }
      }
    }
  | Fetch(_) => service.pendingMessageFailure = Null.make(#recoverable)
  | _ =>
    if NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
      service.pendingMessageFailure = Null.make(#recoverable)
    } else {
      service.pendingMessageFailure = Null.make(#unrecoverable)
      if !Log.isErrorMaybeAppPasswordPermissions(reason) {
        Log.error(
          Log.logger,
          "handleSendMessageFailure received unknown error",
          {"safeMessage": JsPromise.rawMessage(reason)},
        )
      }
    }
  }
  Store.commit(service)
}

let storeSent = (service: Store.service, message: State.message) => {
  // The untagged response body becomes a message view. Preserve all open SDK
  // fields and symbols exactly as the original object spread.
  let view = GroupChatQueryTypes.copyUpdate(message, () =>
    {"$type": "chat.bsky.convo.defs#messageView"}
  )
  service.newMessages->Map.set(message.id, view :> Store.stored)
}

let processPendingMessages = (service: Store.service) => {
  Log.debug(
    Log.logger,
    `processing messages (${Int.toString(service.pendingMessages->Map.size)} remaining)`,
    dict{},
  )
  switch service.pendingMessages
  ->Map.values
  ->IteratorObject.asIterable
  ->Array.fromIterable
  ->Array.shift {
  | None =>
    service.isProcessingPendingMessages = false
    Promise.resolve()
  | Some({id, message}) =>
    let run = NativeControl.createAwaitPairGuard(
      () => {
        service.isProcessingPendingMessages = true
        Client.call(service.chatClient, sendMessage, {convoId: service.convoId, message})
      },
      response => {
        service.pendingMessages->Map.delete(id)->ignore
        storeSent(service, response)
        Store.commit(service)
        // The original waits on the next queue item inside the same catch.
        processPending(service)
      },
      _ => (),
      reason => {
        handleSendMessageFailure(service, reason)
        service.isProcessingPendingMessages = false
      },
    )
    run()
  }
}

let batchRetryPendingMessages = (service: Store.service) => {
  if service.pendingMessageFailure === Null.null {
    Promise.resolve()
  } else {
    let messages =
      service.pendingMessages->Map.values->IteratorObject.asIterable->Array.fromIterable
    if messages->Array.length === 0 {
      Promise.resolve()
    } else {
      service.pendingMessageFailure = Null.null
      Store.commit(service)
      Log.debug(
        Log.logger,
        `batch retrying ${Int.toString(service.pendingMessages->Map.size)} pending messages`,
        dict{},
      )
      let run = NativeControl.createAwaitFinallyGuardWithSuccess(
        () => (),
        () =>
          Client.call(
            service.chatClient,
            sendMessageBatch,
            {
              items: messages->Array.map(pending => {
                convoId: service.convoId,
                message: pending.message,
              }),
            },
          ),
        reason => handleSendMessageFailure(service, reason),
        () => (),
        response => {
          for item of Array.asIterable(response.items) {
            storeSent(service, item)
          }
          for pending of Array.asIterable(messages) {
            service.pendingMessages->Map.delete(pending.id)->ignore
          }
          Store.commit(service)
          Log.debug(
            Log.logger,
            `sent ${Int.toString(service.pendingMessages->Map.size)} pending messages`,
            dict{},
          )
        },
      )
      run()
    }
  }
}

let deleteMessage = (service: Store.service, messageId) => {
  Log.debug(Log.logger, "delete message", dict{})
  service.deletedMessages->Set.add(messageId)
  Store.commit(service)
  NativeControl.createAwaitGuard(
    () =>
      RetryInterop.networkRetry(2.0, () =>
        Client.call(service.chatClient, deleteMessageForSelf, {convoId: service.convoId, messageId})
      ),
    () => (),
    reason => {
      Log.logFailure("failed to delete message", reason)
      service.deletedMessages->Set.delete(messageId)->ignore
      Store.commit(service)
      JsExn.throw(reason)
    },
  )()
}
