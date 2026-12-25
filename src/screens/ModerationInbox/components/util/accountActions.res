module Types = InboxModerationTypes
module JsValue = Bindings.JsValue

let isAppealDecision = (action: Types.action) =>
  switch action.kind {
  | "contentRemoved" | "accountSuspended" | "accountTakedown" | "labelApplied" => true
  | _ => false
  }

let currentAccountAction = (data: Types.detail, actions: array<Types.action>) => {
  if !Types.hasDid(data.subject) {
    None
  } else {
    let kind = switch data.enforcement.state {
    | "takendown" => Some("accountTakedown")
    | "suspended" => Some("accountSuspended")
    | _ => None
    }
    kind->Option.flatMap(kind =>
      actions->Array.find(action => action.kind == kind && !JsValue.isTruthy(action.reversedAt))
    )
  }
}

let appealAction = (data: Types.detail, actions: array<Types.action>) =>
  if (
    Types.hasDid(data.subject) &&
    (data.enforcement.state == "takendown" || data.enforcement.state == "suspended")
  ) {
    currentAccountAction(data, actions)
  } else {
    actions->Array.find(action => !JsValue.isTruthy(action.reversedAt) && isAppealDecision(action))
  }

type reference = {
  @as("$type")
  kind: [
    | #"tools.ozone.inbox.appealActionedSubject#actionRef"
    | #"tools.ozone.inbox.appealActionedSubject#takedownRef"
  ],
  id?: float,
}

let appealReference = (data: Types.detail, action) =>
  switch action {
  | Some(action) if JsValue.isTruthy(action) =>
    Some({kind: #"tools.ozone.inbox.appealActionedSubject#actionRef", id: action.Types.id})
  | _
    if Types.hasDid(data.subject) &&
    (data.enforcement.state == "takendown" || data.enforcement.state == "suspended") =>
    Some({kind: #"tools.ozone.inbox.appealActionedSubject#takedownRef"})
  | _ => None
  }
