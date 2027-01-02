type clients = {appviewClient: RescriptAtproto.Client.t, chatClient: RescriptAtproto.Client.t}
type postStrongRef = {cid: string, uri: string}
type strongRef = {uri: string, cid: string}

type postRecord = {
  @as("type") tag: [#record],
  record: postStrongRef,
  kind: [#post],
  view: RescriptAtproto.PostView.t,
}

type feedRecord = {
  @as("type") tag: [#record],
  record: strongRef,
  kind: [#feed],
  view: RescriptAtproto.FeedView.t,
}

type listRecord = {
  @as("type") tag: [#record],
  record: strongRef,
  kind: [#list],
  view: RescriptAtproto.Graph.listView,
}

type packRecord = {
  @as("type") tag: [#record],
  record: strongRef,
  kind: [#"starter-pack"],
  view: StarterPackQueryContext.pack,
}

type inviteLink = {
  @as("type") tag: [#"chat-invite"],
  uri: string,
  code: string,
  view: ChatInviteContext.preview,
}

type externalLink = {
  @as("type") tag: [#"external"],
  uri: string,
  title: string,
  description: string,
  thumb: option<MediaImageTypes.composerImage>,
}

type previewExternalLink = {
  @as("type") tag: [#"external"],
  uri: string,
  title: string,
  description: string,
  thumb: option<MediaImageTypes.composerImage>,
  authorDid: option<string>,
  associatedRefs: unknown,
  view: unknown,
  data: unknown,
}

// The full SDK objects keep their native fields. This is a safe record
// projection for the common discriminant, not a reconstruction of a view.
type resolvedLink = {@as("type") tag: [#record | #"chat-invite" | #"external"]}
@get external resolvedRecord: resolvedLink => strongRef = "record"

@unboxed
type returned = Immediate(resolvedLink) | Awaited(JsPromise.nativePromise<externalLink>)

external assimilate: ((clients, string) => promise<returned>) => (
  clients,
  string,
) => promise<resolvedLink> = "%identity"
