let \"RQKEY_ROOT": string
let \"RQKEY_FEATURED": array<string>
let \"RQKEY_SEARCH": string => array<string>
type page = {next: string, results: array<GifPickerTypes.gif>}
type result = dict<unknown>
type data = {pages: array<page>}
@get external data: result => Nullable.t<data> = "data"
@get external fetchNextPage: result => unit => promise<unknown> = "fetchNextPage"
@get external isFetchingNextPage: result => bool = "isFetchingNextPage"
@get external hasNextPage: result => bool = "hasNextPage"
@get external error: result => unknown = "error"
@get external isPending: result => bool = "isPending"
@get external isError: result => bool = "isError"
@get external isSearching: result => bool = "isSearching"
@get external refetch: result => unit => promise<unknown> = "refetch"
type options = {enabled?: bool}
let useFeaturedGifsQuery: Nullable.t<options> => result
let useGifSearchQuery: (string, Nullable.t<options>) => result
