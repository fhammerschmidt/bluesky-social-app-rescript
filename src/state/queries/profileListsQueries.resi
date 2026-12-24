type page
let \"RQKEY_ROOT": string
let \"RQKEY": string => array<string>
type options = {enabled?: bool}

let useProfileListsQuery: (
  string,
  Nullable.t<options>,
) => Bindings.ReactQuery.infiniteQueryResult<page>
