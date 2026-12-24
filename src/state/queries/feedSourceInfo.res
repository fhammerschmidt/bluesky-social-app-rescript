type route = {href: string, name: string, params: dict<string>}

@tag("type")
type t =
  | @as("feed")
  Feed({
      view: RescriptAtproto.FeedView.t,
      uri: string,
      feedDescriptor: string,
      cid: string,
      route: route,
      avatar: Nullable.t<string>,
      displayName: string,
      description: Bindings.RichText.t,
      creatorDid: string,
      creatorHandle: string,
      likeCount: Nullable.t<float>,
      acceptsInteractions: Nullable.t<bool>,
      likeUri: Nullable.t<string>,
      contentMode: Nullable.t<string>,
    })
  | @as("list")
  List({
      view: RescriptAtproto.Graph.listView,
      uri: string,
      feedDescriptor: string,
      route: route,
      cid: string,
      avatar: Nullable.t<string>,
      description: Bindings.RichText.t,
      creatorDid: string,
      creatorHandle: string,
      displayName: string,
      contentMode: unit,
    })

@get external uri: t => string = "uri"
@get external kind: t => [#feed | #list] = "type"
@get external creatorHandle: t => string = "creatorHandle"
@get external creatorDid: t => string = "creatorDid"
@get external displayName: t => string = "displayName"
@get external avatar: t => Nullable.t<string> = "avatar"
@get external description: t => Nullable.t<Bindings.RichText.t> = "description"
@get external likeCount: t => Nullable.t<float> = "likeCount"

let isFeedSourceFeedInfo = feed => kind(feed) == #feed
type queryProps = {uri: string}
let feedSourceInfoQueryKey = ({uri}: queryProps) => ["getFeedSourceInfo", uri]

@module("#/routes") @scope("router")
external matchPath: string => (string, dict<string>) = "matchPath"

let routeForUri = uri => {
  let parsed = RescriptAtproto.AtUri.make(uri)
  let collection =
    RescriptAtproto.AtUri.collection(parsed) == "app.bsky.feed.generator" ? "feed" : "lists"
  let href = `/profile/${RescriptAtproto.AtUri.hostname(
      parsed,
    )}/${collection}/${RescriptAtproto.AtUri.rkey(parsed)}`
  let (name, params) = matchPath(href)
  {href, name, params}
}

let richDescription = (text, facets) => {
  let text = text->Nullable.toOption->Option.getOr("")
  let copiedFacets = switch facets->Nullable.toOption {
  | Some(facets) => facets->Array.slice(~start=0, ~end=facets->Array.length)
  | None => []
  }
  let description = Bindings.RichText.make({text, facets: Some(copiedFacets)})
  if !Bindings.JsValue.isTruthy(facets) {
    Bindings.RichText.detectFacetsWithoutResolution(description)
  }
  description
}

let hydrateFeedGenerator = view => {
  let uri = RescriptAtproto.FeedView.uri(view)
  let route = routeForUri(uri)
  let description = richDescription(
    RescriptAtproto.FeedView.description(view),
    Bindings.RichText.feedDescriptionFacets(view),
  )
  let creator = RescriptAtproto.FeedView.creator(view)
  let name = RescriptAtproto.FeedView.displayName(view)
  Feed({
    view,
    uri,
    feedDescriptor: `feedgen|${uri}`,
    cid: RescriptAtproto.FeedView.cid(view),
    route,
    avatar: RescriptAtproto.FeedView.avatar(view),
    displayName: Bindings.JsValue.isTruthy(name)
      ? DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
      : Bindings.Lingui.global->Bindings.Lingui.translate(
          Bindings.Lingui.msgTag`Feed by ${Bindings.Lingui.Text(
            Handles.sanitizeHandle(
              RescriptAtproto.FeedView.creatorHandle(creator),
              Some("@"),
              None,
            ),
          )}`,
        ),
    description,
    creatorDid: RescriptAtproto.FeedView.creatorDid(creator),
    creatorHandle: RescriptAtproto.FeedView.creatorHandle(creator),
    likeCount: RescriptAtproto.FeedView.likeCount(view),
    acceptsInteractions: RescriptAtproto.FeedView.acceptsInteractions(view),
    likeUri: switch RescriptAtproto.FeedView.viewer(view) {
    | Nullable.Value(viewer) => viewer.like
    | _ => Nullable.undefined
    },
    contentMode: RescriptAtproto.FeedView.contentMode(view),
  })
}

let hydrateList = view => {
  let uri = RescriptAtproto.Graph.listUri(view)
  let route = routeForUri(uri)
  let description = richDescription(
    RescriptAtproto.Graph.listDescription(view),
    Bindings.RichText.listDescriptionFacets(view),
  )
  let creator = RescriptAtproto.Graph.listCreator(view)
  let name = RescriptAtproto.Graph.listName(view)
  List({
    view,
    uri,
    feedDescriptor: `list|${uri}`,
    route,
    cid: RescriptAtproto.Graph.listCid(view),
    avatar: RescriptAtproto.Graph.listAvatar(view),
    description,
    creatorDid: RescriptAtproto.Graph.creatorDid(creator),
    creatorHandle: RescriptAtproto.Graph.creatorHandle(creator),
    displayName: Bindings.JsValue.isTruthy(name)
      ? DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
      : Bindings.Lingui.global->Bindings.Lingui.translate(
          Bindings.Lingui.msgTag`User List by ${Bindings.Lingui.Text(
            Handles.sanitizeHandle(RescriptAtproto.Graph.creatorHandle(creator), Some("@"), None),
          )}`,
        ),
    contentMode: (),
  })
}

let getFeedTypeFromUri = uri =>
  uri
  ->RescriptAtproto.AtUri.make
  ->RescriptAtproto.AtUri.pathname
  ->String.includes("app.bsky.feed.generator")
    ? #feed
    : #list

let getAvatarTypeFromUri = uri => getFeedTypeFromUri(uri) == #feed ? #algo : #list

@module("#/state/session")
external useAppviewClient: unit => RescriptAtproto.Client.t = "useAppviewClient"

@module("#/state/queries") @scope("STALE") external infinity: float = "INFINITY"
type generatorParams = {feed: string}
type generatorResult = {view: RescriptAtproto.FeedView.t}
type listParams = {list: string, limit: int}
type listResult = {list: RescriptAtproto.Graph.listView}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getFeedGenerator: RescriptAtproto.Client.method<generatorParams, generatorResult> =
  "getFeedGenerator"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getList: RescriptAtproto.Client.method<listParams, listResult> = "getList"

let useFeedSourceInfoQuery = ({uri} as props: queryProps) => {
  let kind = getFeedTypeFromUri(uri)
  let client = useAppviewClient()
  Bindings.ReactQuery.useQueryWithError({
    staleTime: infinity,
    queryKey: feedSourceInfoQueryKey(props),
    queryFn: async () =>
      if kind == #feed {
        let {view} = await client->RescriptAtproto.Client.call(getFeedGenerator, {feed: uri})
        hydrateFeedGenerator(view)
      } else {
        let {list} = await client->RescriptAtproto.Client.call(getList, {list: uri, limit: 1})
        hydrateList(list)
      },
  })
}

@module("#/state/queries/resolve-uri")
external precacheResolvedUri: (Bindings.ReactQuery.client, string, string) => unit =
  "precacheResolvedUri"

@module("#/state/queries/list") external listQueryKey: string => array<string> = "RQKEY"

let precacheFeed = (queryClient, hydratedFeed) => {
  precacheResolvedUri(queryClient, creatorHandle(hydratedFeed), creatorDid(hydratedFeed))
  queryClient
  ->Bindings.ReactQuery.setQueryData(feedSourceInfoQueryKey({uri: uri(hydratedFeed)}), hydratedFeed)
  ->ignore
}

let precacheList = (queryClient, list) => {
  let creator = RescriptAtproto.Graph.listCreator(list)
  precacheResolvedUri(
    queryClient,
    RescriptAtproto.Graph.creatorHandle(creator),
    RescriptAtproto.Graph.creatorDid(creator),
  )
  queryClient
  ->Bindings.ReactQuery.setQueryData(listQueryKey(RescriptAtproto.Graph.listUri(list)), list)
  ->ignore
}

let precacheFeedFromGeneratorView = (queryClient, view) =>
  precacheFeed(queryClient, hydrateFeedGenerator(view))
