type client
@module("@tanstack/react-query") external useQueryClient: unit => client = "useQueryClient"

type queryKey
type queryCache
type query
type findOptions = {queryKey: queryKey}
@send external getQueryCache: client => queryCache = "getQueryCache"
@send @return(nullable) external find: (queryCache, findOptions) => option<query> = "find"
@send external getObserversCount: query => int = "getObserversCount"
@send external fetch: query => promise<unknown> = "fetch"
