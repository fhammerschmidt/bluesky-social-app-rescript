let \"RQKEY": string => array<string>

let useMyListsQuery: string => Bindings.ReactQuery.observedQueryResult<
  array<RescriptAtproto.Graph.listView>,
>

let invalidate: (Bindings.ReactQuery.client, option<string>) => unit
