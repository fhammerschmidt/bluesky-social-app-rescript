type page
let \"RQKEY_ROOT": string
let \"RQKEY": string => array<string>
type options = {enabled: option<bool>}

let useProfileListsQuery: (
  string,
  Nullable.t<options>,
) => Bindings.ReactQuery.infiniteQueryResult<page>

@get external pageLists: page => array<RescriptAtproto.Graph.listView> = "lists"
