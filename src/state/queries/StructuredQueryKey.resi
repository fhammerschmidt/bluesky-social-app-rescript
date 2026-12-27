type options = {persistedVersion?: float}
type structured<'args> = (string, 'args, options)
let createQueryKey: (string, 'args, option<options>) => structured<'args>
let isQueryPersisted: 'a => bool
let truncateAndInvalidate: (ReactQuery.client, ReactQuery.queryKey) => promise<unit>

external asQueryKey: structured<'args> => ReactQuery.queryKey = "%identity"
