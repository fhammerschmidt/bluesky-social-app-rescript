module Query = ReactQuery
type clients = {appviewClient: RescriptAtproto.Client.t, chatClient: RescriptAtproto.Client.t}
type resolvedLink = ResolveApiTypes.resolvedLink
type resolvedExternalLink = ResolveApiTypes.externalLink

@module("#/lib/api/resolve")
external resolveLink: (clients, string) => promise<resolvedLink> = "resolveLink"

@module("#/lib/api/resolve")
external resolveGif: GifPickerTypes.gif => promise<resolvedExternalLink> = "resolveGif"

@module("#/state/session")
external useChatClient: unit => RescriptAtproto.Client.t = "useChatClient"

@module("#/state/queries/index") @scope(("STALE", "HOURS")) external oneHour: float = "ONE"

let \"RQKEY_LINK_ROOT" = "resolve-link"
let \"RQKEY_LINK" = url => [\"RQKEY_LINK_ROOT", url]
let \"RQKEY_GIF_ROOT" = "resolve-gif"
let \"RQKEY_GIF" = url => [\"RQKEY_GIF_ROOT", url]

let resolveLinkQueryOptions = (clients, url) =>
  Query.defineStaleQueryOptions({
    staleTime: oneHour,
    queryKey: \"RQKEY_LINK"(url),
    queryFn: () => resolveLink(clients, url),
  })

let enabledLinkQueryOptions = (clients, url, enabled): Query.enabledStaleQueryOptions<
  array<string>,
  resolvedLink,
> => {
  let {staleTime, queryKey, queryFn} = resolveLinkQueryOptions(clients, url)
  {staleTime, queryKey, queryFn, enabled}
}

let useResolveLinkQuery = url => {
  let appviewClient = ListQueryContext.useAppviewClient()
  let chatClient = useChatClient()
  Query.useStaleQuery(resolveLinkQueryOptions({appviewClient, chatClient}, url))
}

let fetchResolveLinkQuery = (queryClient, clients, url) =>
  Query.fetchStaleQuery(queryClient, resolveLinkQueryOptions(clients, url))

let precacheResolveLinkQuery = (queryClient, url, resolvedLink) =>
  Query.setQueryData(queryClient, \"RQKEY_LINK"(url), resolvedLink)->ignore

// GIF metadata work needs no ATProto client.
let gifQueryOptions = (gif: GifPickerTypes.gif): Query.staleQueryOptions<
  array<string>,
  resolvedExternalLink,
> => {
  staleTime: oneHour,
  queryKey: \"RQKEY_GIF"(gif.url),
  queryFn: async () => await resolveGif(gif),
}

let useResolveGifQuery = gif => Query.useStaleQuery(gifQueryOptions(gif))

let fetchResolveGifQuery = (queryClient, gif) =>
  Query.fetchStaleQuery(queryClient, gifQueryOptions(gif))
