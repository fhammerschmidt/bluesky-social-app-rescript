module Store = ConvoMessageStore
module State = ConvoStateTypes
module Client = RescriptAtproto.Client
module Log = ConvoHistoryPolicy

type params = {messageId: string, value: string, convoId: string}
type response = {message: unknown}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external add: Client.method<params, response> = "addReaction"

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external remove: Client.method<params, unknown> = "removeReaction"

@get @return(nullable)
external reactions: State.message => option<array<DmLexicon.reaction>> = "reactions"

type location = Past | New

let location = (service: Store.service, id) =>
  if service.pastMessages->Map.has(id) {
    Some(Past)
  } else if service.newMessages->Map.has(id) {
    Some(New)
  } else {
    None
  }

let messagesAt = (service: Store.service, location) =>
  switch location {
  | Past => service.pastMessages
  | New => service.newMessages
  }

let restoreMessage = (service: Store.service, location, messageId, previous) =>
  () => {
    messagesAt(service, location)->Map.set(messageId, previous)
    Store.commit(service)
  }

let addOptimistic = (service: Store.service, id, optimistic: DmLexicon.reaction) =>
  switch location(service, id) {
  | Some(location) =>
    let messages = messagesAt(service, location)
    switch LexiconBindings.asType(Store.messageSchema, messages->Map.get(id)) {
    | Nullable.Value(previous) =>
      let current = reactions(previous)->Option.getOr([])
      // Preserve the established distinction: historical rows limit the
      // sender's reactions; new rows check all reactions/emoji values.
      let existing = switch location {
      | Past =>
        current->Array.some(reaction =>
          reaction.sender.did === service.senderUserDid && reaction.value === optimistic.value
        )
      | New => current->Array.some(reaction => reaction.value === optimistic.value)
      }
      if existing {
        None
      } else {
        let count = switch location {
        | Past =>
          current
          ->Array.filter(reaction => reaction.sender.did === service.senderUserDid)
          ->Array.length
        | New => current->Array.length
        }
        if count >= 5 {
          JsError.throwWithMessage("Maximum reactions reached")
        }
        let next = current->Array.asIterable->Array.fromIterable
        next->Array.push(optimistic)->ignore
        let updated = GroupChatQueryTypes.copyUpdate(previous, () => {"reactions": next})
        messages->Map.set(id, updated :> Store.stored)
        Store.commit(service)
        Some(restoreMessage(service, location, id, previous :> Store.stored))
      }
    | _ => None
    }
  | None => None
  }

let removeOptimistic = (service: Store.service, id, emoji) =>
  switch location(service, id) {
  | Some(location) =>
    let messages = messagesAt(service, location)
    switch LexiconBindings.asType(Store.messageSchema, messages->Map.get(id)) {
    | Nullable.Value(previous) =>
      let next =
        reactions(previous)->Option.map(values =>
          values->Array.filter(reaction =>
            reaction.value !== emoji || reaction.sender.did !== service.senderUserDid
          )
        )
      // The original spread includes the reactions property even when undefined.
      let updated = GroupChatQueryTypes.copyUpdate(previous, () => {"reactions": next})
      messages->Map.set(id, updated :> Store.stored)
      Store.commit(service)
      Some(restoreMessage(service, location, id, previous :> Store.stored))
    | _ => None
    }
  | None => None
  }

let addReaction = (service: Store.service, id, emoji) => {
  let optimistic: DmLexicon.reaction = {
    value: emoji,
    sender: {did: service.senderUserDid},
    createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
  }
  let restore = addOptimistic(service, id, optimistic)
  let run = NativeControl.createAwaitFinallyGuardWithSuccess(
    () => (),
    () => {
      Log.debugMessage(Log.logger, `Adding reaction ${emoji} to message ${id}`)
      Client.call(service.chatClient, add, {messageId: id, value: emoji, convoId: service.convoId})
    },
    reason => {
      restore->Option.forEach(restore => restore())
      JsExn.throw(reason)
    },
    () => (),
    response => {
      switch LexiconBindings.asType(Store.messageSchema, response.message) {
      | Nullable.Value(message) =>
        location(service, id)->Option.forEach(location => {
          messagesAt(service, location)->Map.set(id, message :> Store.stored)
          Store.commit(service)
        })
      | _ => ()
      }
    },
  )
  run()
}

let removeReaction = (service: Store.service, id, emoji) => {
  let restore = removeOptimistic(service, id, emoji)
  NativeControl.createAwaitGuard(
    () => {
      Log.debugMessage(Log.logger, `Removing reaction ${emoji} from message ${id}`)
      Client.call(
        service.chatClient,
        remove,
        {messageId: id, value: emoji, convoId: service.convoId},
      )
    },
    () => (),
    reason => {
      restore->Option.forEach(restore => restore())
      JsExn.throw(reason)
    },
  )()
}
