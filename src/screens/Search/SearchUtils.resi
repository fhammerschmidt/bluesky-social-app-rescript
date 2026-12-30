type params = dict<string>
type result = {query: string, params: params}
let parseSearchQuery: string => result
