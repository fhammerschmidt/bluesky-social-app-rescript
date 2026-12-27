module Types = GroupChatQueryTypes

type snapshot = {
  prevConvo: Nullable.t<Types.convo>,
  prevListEntries: array<(ReactQuery.queryKey, Nullable.t<Types.listData>)>,
}

@module("../conversation") external convoKey: string => array<string> = "RQKEY"
@module("../list-conversations") external convoListKey: string = "RQKEY_ROOT"

let updateConvoOptimistic = (queryClient, convoId, updater: Types.convo => option<Types.convo>) => {
  let prevConvo = ReactQuery.getQueryData(queryClient, convoKey(convoId))
  let prevListEntries = ReactQuery.getQueriesData(queryClient, {queryKey: [convoListKey]})
  ReactQuery.updateQueryData(queryClient, convoKey(convoId), prev =>
    switch prev {
    | Nullable.Value(convo) => updater(convo)->Option.getOr(convo)->Nullable.make
    | _ => Nullable.undefined
    }
  )->ignore
  ReactQuery.setQueriesData(queryClient, {queryKey: [convoListKey]}, (
    prev: Nullable.t<Types.listData>,
  ) =>
    switch prev {
    | Nullable.Value(data) if JsValue.isTruthy(data.pages) =>
      Types.copyUpdate(data, () => {
        Types.pages: data.pages->JsArray.map(
          page =>
            Types.copyUpdate(
              page,
              () => {
                Types.convos: page.convos->JsArray.map(
                  convo => convo.id == convoId ? updater(convo)->Option.getOr(convo) : convo,
                ),
              },
            ),
        ),
      })->Nullable.make
    | _ => Nullable.undefined
    }
  )->ignore
  {prevConvo, prevListEntries}
}

let rollbackConvoOptimistic = (queryClient, convoId, snapshot) => {
  if JsValue.isTruthy(snapshot.prevConvo) {
    ReactQuery.setQueryData(queryClient, convoKey(convoId), snapshot.prevConvo)->ignore
  }
  for entry of Array.asIterable(snapshot.prevListEntries) {
    let (key, data) = entry
    ReactQuery.setQueryData(queryClient, key, data)->ignore
  }
}
