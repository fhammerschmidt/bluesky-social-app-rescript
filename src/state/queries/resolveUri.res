module Query = Bindings.ReactQuery
module AtUri = RescriptAtproto.AtUri

let rqkeyRoot = "resolved-did"
let \"RQKEY" = didOrHandle => [rqkeyRoot, didOrHandle]

@module("#/state/queries") @scope(("STALE", "HOURS")) external oneHour: float = "ONE"
type resolveHandleParams = {handle: string}
type resolvedDid = {did: string}

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external resolveHandle: RescriptAtproto.Client.method<resolveHandleParams, resolvedDid> =
  "resolveHandle"

@module("./profile")
external useUnstableProfileViewCache: unit => UnstableProfileCache.cache =
  "useUnstableProfileViewCache"

let resolvedDidQueryOptions = (client, getUnstableProfile, didOrHandle): Query.initialQueryOptions<
  array<string>,
  string,
> =>
  Query.defineQueryOptions({
    Query.staleTime: oneHour,
    queryKey: \"RQKEY"(didOrHandle->Option.getOr("")),
    queryFn: async () => {
      switch didOrHandle {
      | Some(didOrHandle) if Bindings.JsValue.isTruthy(didOrHandle) =>
        if String.startsWith(didOrHandle, "did:") {
          didOrHandle
        } else {
          // Resolution must stay on the appview client, not the user's PDS.
          let data = await RescriptAtproto.Client.call(client, resolveHandle, {handle: didOrHandle})
          data.did
        }
      | _ => ""
      }
    },
    initialData: () =>
      switch didOrHandle {
      | Some(didOrHandle) if Bindings.JsValue.isTruthy(didOrHandle) =>
        getUnstableProfile(didOrHandle)
        ->Nullable.toOption
        ->Option.map(Bindings.ProfileModeration.did)
      | _ => None
      },
    enabled: Bindings.JsValue.isTruthy(didOrHandle),
  })

type resolvedUri = {did: string, uri: AtUri.uriString}

let useResolveUriQuery = uri => {
  let uri = uri->Nullable.toOption->Option.filter(Bindings.JsValue.isTruthy)->Option.getOr("")
  let urip = AtUri.make(uri)
  let host = AtUri.host(urip)
  let client = ListQueryContext.useAppviewClient()
  let {getUnstableProfile} = useUnstableProfileViewCache()
  let options = resolvedDidQueryOptions(client, getUnstableProfile, Some(host))
  Query.useSelectedInitialQuery({
    Query.staleTime: options.staleTime,
    queryKey: options.queryKey,
    queryFn: options.queryFn,
    initialData: options.initialData,
    enabled: options.enabled,
    select: did => {
      did,
      uri: AtUri.makeRecord(did, AtUri.collection(urip), AtUri.rkey(urip))->AtUri.toString,
    },
  })
}

let useResolveDidQuery = didOrHandle => {
  let client = ListQueryContext.useAppviewClient()
  let {getUnstableProfile} = useUnstableProfileViewCache()
  Query.useInitialQuery(
    resolvedDidQueryOptions(client, getUnstableProfile, didOrHandle->Nullable.toOption),
  )
}

let precacheResolvedUri = (queryClient, handle, did) =>
  Query.setQueryData(queryClient, \"RQKEY"(handle), did)->ignore
