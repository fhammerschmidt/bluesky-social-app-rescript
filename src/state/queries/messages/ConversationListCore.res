// Actual list keys and cache operations shared by the query/provider and all
// conversation mutations. No provider dependency, so cache users stay acyclic.
module Types = GroupChatQueryTypes

type statusFilter = [#accepted | #request | #all]
type readFilter = [#all | #unread]
type kindFilter = [#all | #group | #direct]
type lockFilter = [#unlocked | #locked | #"locked-permanently"]
let rootKey = "convo-list"

let queryKey = (
  status: statusFilter,
  readState,
  kind,
  lockStatus: option<lockFilter>,
  limit: option<float>,
) => (rootKey, status, readState->Option.getOr(#all), kind->Option.getOr(#all), lockStatus, limit)

let partial = (status: statusFilter, readState: option<readFilter>) =>
  switch readState {
  | Some(read) => [rootKey, status :> string, read :> string]
  | None => [rootKey, status :> string]
  }

let partialKey = status => partial(status, None)
let partialReadKey = (status, readState) => partial(status, Some(readState))

@get external unreadCount: Types.convo => float = "unreadCount"
@get external rowStatus: Types.convo => string = "status"
type group = {lockStatus: lockFilter}

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupSchema: LexiconBindings.schema<group> = "groupConvo"

let keyPart = (key, index) => JsArray.getNullable(key, index)
let stringPart = value => Nullable.make(JsValue.toUnknown(value))

let convoMatchesQueryKey = (convo: Types.convo, key: array<unknown>) => {
  let status = keyPart(key, 1)
  let readState = keyPart(key, 2)
  let kind = keyPart(key, 3)
  let lockStatus = keyPart(key, 4)
  if status !== stringPart("all") && status !== stringPart(rowStatus(convo)) {
    false
  } else if readState === stringPart("unread") && unreadCount(convo) == 0.0 {
    false
  } else {
    switch LexiconBindings.asType(groupSchema, convo.kind) {
    | Nullable.Value(group) =>
      kind !== stringPart("direct") &&
        (!JsValue.isTruthy(lockStatus) ||
        lockStatus === Nullable.make(JsValue.toUnknown(group.lockStatus)))
    | _ =>
      kind !== stringPart("group") &&
        (!JsValue.isTruthy(lockStatus) || lockStatus === stringPart("unlocked"))
    }
  }
}

let findConvo = (id, data: Types.listData) => {
  let found = ref(Nullable.null)
  for page of Array.asIterable(data.pages) {
    for convo of Array.asIterable(page.convos) {
      if convo.id == id {
        found := Nullable.make(convo)
        break
      }
    }
    if JsValue.isTruthy(found.contents) {
      break
    }
  }
  found.contents
}

let convoPredicate = (convo: Types.convo) =>
  (query: ReactQuery.query) => {
    let state: ReactQuery.cacheState<Types.listData> = ReactQuery.queryState(query)
    switch state.cacheData {
    | Nullable.Value(data) if JsValue.isTruthy(findConvo(convo.id, data)) => true
    | _ => convoMatchesQueryKey(convo, ReactQuery.queryKey(query))
    }
  }

let update = (id, old: Nullable.t<Types.listData>, f) =>
  switch old {
  | Nullable.Value(data) =>
    Types.copyUpdate(data, () => {
      Types.updatedListPages: data.pages->JsArray.map(page =>
        Types.copyUpdate(
          page,
          () => {
            Types.updatedPageConvos: page.convos->JsArray.map(
              convo => convo.id == id ? f(convo) : convo,
            ),
          },
        )
      ),
    })->Nullable.make
  | _ => old
  }

let optimisticDelete = (id, old: Nullable.t<Types.listData>) =>
  switch old {
  | Nullable.Value(data) =>
    Types.copyUpdate(data, () => {
      Types.updatedListPages: data.pages->JsArray.map(page =>
        Types.copyUpdate(
          page,
          () => {Types.updatedPageConvos: page.convos->Array.filter(convo => convo.id != id)},
        )
      ),
    })->Nullable.make
  | _ => old
  }

type unreadOverride = {@as("unreadCount") nextUnreadCount: float}
let clearUnread = (row: Types.convo) => Types.copyUpdate(row, () => {nextUnreadCount: 0.0})

let useOnMarkAsRead = () => {
  let queryClient = ReactQuery.useQueryClient()
  React.useCallback1(id => {
    ReactQuery.setQueriesData(queryClient, {queryKey: [rootKey]}, old =>
      update(id, old, clearUnread)
    )->ignore
  }, [queryClient])
}
