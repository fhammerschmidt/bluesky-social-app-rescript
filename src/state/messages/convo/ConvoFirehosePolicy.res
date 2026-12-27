module Store = ConvoMessageStore
module State = ConvoStateTypes
module Logs = ChatListLogTypes
module Lex = LexiconBindings

@get external rawRevision: unknown => unknown = "rev"
@get external rawMessage: unknown => unknown = "message"
@get external systemMessage: unknown => State.systemMessage = "message"
@get external relatedProfiles: unknown => unknown = "relatedProfiles"

let toSystemMessageView = event => {
  let isSystem =
    Lex.isType(Logs.logAddMember, event) ||
    Lex.isType(Logs.logRemoveMember, event) ||
    Lex.isType(Logs.logMemberJoin, event) ||
    Lex.isType(Logs.logMemberLeave, event) ||
    Lex.isType(Logs.logLockConvo, event) ||
    Lex.isType(Logs.logUnlockConvo, event) ||
    Lex.isType(Logs.logLockConvoPermanently, event) ||
    Lex.isType(Logs.logEditGroup, event) ||
    Lex.isType(Logs.logCreateJoinLink, event) ||
    Lex.isType(Logs.logEditJoinLink, event) ||
    Lex.isType(Logs.logEnableJoinLink, event) ||
    Lex.isType(Logs.logDisableJoinLink, event)
  if isSystem {
    let view = systemMessage(event)
    JsValue.isTruthy(view) ? Some(view) : None
  } else {
    None
  }
}

type messageEvent =
  | Created(State.message)
  | Deleted(State.deletedMessage)
  | Reacted(State.message)
  | System(State.systemMessage)
  | Ignored

let classify = event => {
  // Native lexicon unions are open. Check the actual SDK tag before narrowing.
  let current = if Lex.isType(Logs.logCreateMessage, event) {
    switch Lex.asType(Store.messageSchema, rawMessage(event)) {
    | Nullable.Value(message) => Some(Created(message))
    | _ => None
    }
  } else if Lex.isType(Logs.logDeleteMessage, event) {
    switch Lex.asType(Store.deletedSchema, rawMessage(event)) {
    | Nullable.Value(message) => Some(Deleted(message))
    | _ => None
    }
  } else if Lex.isType(Logs.logAddReaction, event) || Lex.isType(Logs.logRemoveReaction, event) {
    switch Lex.asType(Store.messageSchema, rawMessage(event)) {
    | Nullable.Value(message) => Some(Reacted(message))
    | _ => None
    }
  } else {
    None
  }
  switch current {
  | Some(event) => event
  | None =>
    switch toSystemMessageView(event) {
    | Some(view) => System(view)
    | None => Ignored
    }
  }
}

let applyEvent = (service: Store.service, event) =>
  switch classify(event) {
  | Created(view) =>
    // Replace a history or client-order entry; the committed log determines
    // insertion order for genuinely new messages.
    let stored = (view :> Store.stored)
    if service.pastMessages->Map.has(view.id) {
      service.pastMessages->Map.set(view.id, stored)
    } else {
      if service.newMessages->Map.has(view.id) {
        service.newMessages->Map.delete(view.id)->ignore
      }
      service.newMessages->Map.set(view.id, stored)
    }
    true
  | Deleted(view) =>
    service.pastMessages->Map.delete(view.id)->ignore
    service.newMessages->Map.delete(view.id)->ignore
    service.deletedMessages->Set.add(view.id)
    service.updatesDuringResync->Option.forEach(updates => updates->Map.set(view.id, Null.null))
    true
  | Reacted(view) =>
    service.updatesDuringResync->Option.forEach(updates =>
      updates->Map.set(view.id, Null.make(view))
    )
    let stored = (view :> Store.stored)
    let past = service.pastMessages->Map.has(view.id)
    if past {
      service.pastMessages->Map.set(view.id, stored)
    }
    let next = service.newMessages->Map.has(view.id)
    if next {
      service.newMessages->Map.set(view.id, stored)
    }
    past || next
  | System(view) =>
    let stored = (view :> Store.stored)
    if service.pastMessages->Map.has(view.id) {
      service.pastMessages->Map.set(view.id, stored)
    } else {
      service.newMessages->Map.set(view.id, stored)
    }
    true
  | Ignored => false
  }

let ingest = (service: Store.service, events: array<unknown>) => {
  let needsCommit = ref(false)
  for event of Array.asIterable(events) {
    if JsObject.hasProperty(event, "rev") {
      let raw = rawRevision(event)
      if typeof(raw) === #string {
        let revision = JsValue.toString(raw)
        let uninitialized = !JsValue.isTruthy(service.latestRev)
        if service.oldestRev === Nullable.undefined && uninitialized {
          service.oldestRev = Nullable.make(revision)
        }
        if (
          uninitialized ||
          switch service.latestRev {
          | Some(current) => revision > current
          | None => false
          }
        ) {
          service.latestRev = Some(revision)
          if JsObject.hasProperty(event, "relatedProfiles") {
            let raw = relatedProfiles(event)
            if JsObject.isArray(raw) {
              // Array.isArray proves the collection; element types are from the
              // SDK's relatedProfiles field (the original trusts them).
              module Profiles = {
                external view: unknown => array<ProfileModeration.view> = "%identity"
              }
              for profile of Array.asIterable(Profiles.view(raw)) {
                service.relatedProfiles->Map.set(ProfileModeration.did(profile), profile)
              }
              Store.applyProfileShadows(service)
            }
          }
          if applyEvent(service, event) {
            needsCommit := true
          }
        }
      }
    }
  }
  if needsCommit.contents {
    Store.commit(service)
  }
}
