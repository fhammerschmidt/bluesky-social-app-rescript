module Client = RescriptAtproto.Client
module Types = ResolveApiTypes

@module("./resolveNative") @instanceOf("EmbeddingDisabledError")
type embeddingDisabledError = private JsError.t

@module("./resolveNative") @new
external embeddingDisabled: unit => embeddingDisabledError = "EmbeddingDisabledError"

type embeddingDisabledErrorClass

@module("./resolveNative")
external embeddingDisabledErrorClass: embeddingDisabledErrorClass = "EmbeddingDisabledError"

type handleParams = {handle: string}
type resolvedDid = {did: string}

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external resolveHandle: Client.method<handleParams, resolvedDid> = "resolveHandle"

type postParams = {uris: array<RescriptAtproto.AtUri.uriString>}
type postsResult = {posts: array<RescriptAtproto.PostView.t>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getPosts: Client.method<postParams, postsResult> = "getPosts"

type feedParams = {feed: RescriptAtproto.AtUri.uriString}
type feedResult = {view: RescriptAtproto.FeedView.t}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getFeedGenerator: Client.method<feedParams, feedResult> = "getFeedGenerator"

type listParams = {list: RescriptAtproto.AtUri.uriString}
type listResult = {list: RescriptAtproto.Graph.listView}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getList: Client.method<listParams, listResult> = "getList"

type inviteParams = {codes: array<string>}
type inviteResult = {joinLinkPreviews: array<ChatInviteContext.preview>}

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external getJoinLinkPreviews: Client.method<inviteParams, inviteResult> = "getJoinLinkPreviews"

type packParams = {starterPack: RescriptAtproto.AtUri.uriString}
type packResult = {starterPack: StarterPackQueryContext.pack}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getStarterPack: Client.method<packParams, packResult> = "getStarterPack"

@module("#/lib/link-meta/resolve-short-link")
external resolveShortLink: string => promise<string> = "resolveShortLink"

@module("#/lib/constants") external imageSizeConfig: dict<unknown> = "IMAGE_SIZE_CONFIG_2K_1MB"

@module("#/lib/media/manip")
external downloadAndResize: dict<unknown> => promise<Nullable.t<MediaImageTypes.imageMeta>> =
  "downloadAndResize"

@module("#/state/gallery")
external createComposerImage: MediaImageTypes.imageMeta => promise<
  option<MediaImageTypes.composerImage>,
> = "createComposerImage"

type meta = {
  error: Nullable.t<string>,
  url: string,
  title: Nullable.t<string>,
  description: Nullable.t<string>,
  image: Nullable.t<string>,
  author: Nullable.t<string>,
  associatedRefs: unknown,
  view: unknown,
  data: unknown,
}

// Used only after the metadata image truthiness check.
@get external image: meta => string = "image"

@module("#/lib/link-meta/link-meta")
external getLinkMeta: (string, option<float>, unit => unit) => promise<meta> = "getLinkMeta"

type outcome = [#success | #no_image | #metadata_error | #thumbnail_error | #error]

type telemetry = {
  startMetadata: unit => unit,
  finishMetadata: bool => unit,
  startThumbnail: unit => unit,
  finish: outcome => unit,
}

@module("#/lib/link-meta/linkPreviewTelemetry")
external createLinkPreviewTelemetry: unit => telemetry = "createLinkPreviewTelemetry"

@module("./resolveNative")
external resolveExternalNative: (
  unit => promise<meta>,
  meta => option<promise<option<MediaImageTypes.composerImage>>>,
  (meta, option<MediaImageTypes.composerImage>) => Types.externalLink,
  unit => unit,
) => Bindings.JsPromise.nativePromise<Types.externalLink> = "resolveExternalNative"
