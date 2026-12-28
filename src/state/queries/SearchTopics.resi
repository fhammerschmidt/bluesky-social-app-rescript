type topic = {value: string, postCount: float, postCountWindow: float}
type options = {limit?: float, staleTime?: float, keepPreviousResults?: bool}

let useSearchTopicsQuery: (
  string,
  bool,
  option<options>,
) => ReactQuery.observedQueryResult<array<topic>>
