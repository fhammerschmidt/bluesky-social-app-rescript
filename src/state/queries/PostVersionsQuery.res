module Client = RescriptAtproto.Client
module AtUri = RescriptAtproto.AtUri

type key = {uri: string}
type request = {uri: string}
type result = {versions: array<RescriptAtproto.PostView.t>}
type resolveRequest = {handle: string}
type resolveResult = {did: string}

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external resolveHandle: Client.method<resolveRequest, resolveResult> = "resolveHandle"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getPostVersions: Client.method<request, result> = "getPostVersions"

let createPostVersionsQueryKey = (args: key) =>
  StructuredQueryKey.createQueryKey("post-versions", args, None)

let fetchVersions = async (client, uri) => {
  let uri = switch uri {
  | Some(uri) if JsValue.isTruthy(uri) => uri
  | _ => JsExn.throw(JsError.make("[unreachable] No URI provided"))
  }
  let parsed = AtUri.make(uri)
  if !String.startsWith(AtUri.host(parsed), "did:") {
    let {did} = await Client.call(client, resolveHandle, {handle: AtUri.host(parsed)})
    AtUri.setHost(parsed, did)
  }
  await Client.call(client, getPostVersions, {uri: parsed->AtUri.toString->AtUri.uriStringToString})
}

let usePostVersionsQuery = uri => {
  let client = ListQueryContext.useAppviewClient()
  let keyUri = uri->Option.getOr("")
  ReactQuery.useEnabledStaleQuery({
    queryKey: createPostVersionsQueryKey({uri: keyUri}),
    queryFn: () => fetchVersions(client, uri),
    staleTime: 60000.,
    enabled: JsValue.isTruthy(keyUri),
  })
}

let isNotFound = error =>
  RescriptAtproto.XrpcError.matchMethodError(error, getPostVersions) === Some("NotFound")
