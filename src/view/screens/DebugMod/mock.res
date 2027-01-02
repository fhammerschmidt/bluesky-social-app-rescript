// Local, synthetic lexicon fixtures for the moderation debug screen only.
// Preserve their raw SDK field names and original own optional properties.
let fakeCid = "bafyreiclp443lavogvhj3d2ob2cxbfuscni2k5jk7bebjzg7khl3esabwq"
let fakeImage = "https://bsky.social/about/images/social-card-default-gradient.png"
let now = () => Date.make()->Date.toISOString

type label = {src: string, uri: string, @as("val") value: string, cts: string}
type labelArgs = {@as("val") value: string, uri: string, src?: string}

let label = ({value, uri, ?src}: labelArgs): label => {
  src: switch src {
  | Some(src) if src !== "" => src
  | _ => "did:plc:fake-labeler"
  },
  uri,
  value,
  cts: now(),
}

type actorViewerArgs = {
  muted?: bool,
  mutedByList?: RescriptAtproto.Graph.listView,
  blockedBy?: bool,
  blocking?: string,
  blockingByList?: RescriptAtproto.Graph.listView,
  following?: string,
  followedBy?: string,
}

type actorViewer = {
  muted: option<bool>,
  mutedByList: option<RescriptAtproto.Graph.listView>,
  blockedBy: option<bool>,
  blocking: option<string>,
  blockingByList: option<RescriptAtproto.Graph.listView>,
  following: option<string>,
  followedBy: option<string>,
}

let actorViewerState = (
  {
    ?muted,
    ?mutedByList,
    ?blockedBy,
    ?blocking,
    ?blockingByList,
    ?following,
    ?followedBy,
  }: actorViewerArgs,
): actorViewer => {
  muted,
  mutedByList,
  blockedBy,
  blocking,
  blockingByList,
  following,
  followedBy,
}

type profileArgs = {
  handle: string,
  displayName?: string,
  description?: string,
  viewer?: actorViewer,
  labels?: array<label>,
}

type profile = {
  did: string,
  handle: string,
  displayName: option<string>,
  description: option<string>,
  viewer: option<actorViewer>,
  labels: option<array<label>>,
  avatar?: string,
  banner?: string,
}

let profileViewBasic = (
  {handle, ?displayName, ?description, ?viewer, ?labels}: profileArgs,
): profile => {
  did: `did:web:${handle}`,
  handle,
  displayName,
  description,
  viewer,
  labels,
}

type postArgs = {
  text: string,
  facets?: array<SdkRichText.facet>,
  reply?: RescriptAtproto.PostWire.reply,
  embed?: RescriptAtproto.PostWire.embed,
}

type postRecord = {
  @as("$type") tag: [#"app.bsky.feed.post"],
  text: string,
  facets: option<array<SdkRichText.facet>>,
  reply: option<RescriptAtproto.PostWire.reply>,
  embed: option<RescriptAtproto.PostWire.embed>,
  langs: array<string>,
  createdAt: string,
}

let post = ({text, ?facets, ?reply, ?embed}: postArgs): postRecord => {
  tag: #"app.bsky.feed.post",
  text,
  facets,
  reply,
  embed,
  langs: ["en"],
  createdAt: now(),
}

type image = {thumb: string, fullsize: string, alt: string}

@tag("$type")
type imageEmbed = | @as("app.bsky.embed.images#view") Images({images: array<image>})

let imagesView = () => Images({images: [{thumb: fakeImage, fullsize: fakeImage, alt: ""}]})

type recordView = {
  @as("$type") tag: [#"app.bsky.embed.record#viewRecord"],
  uri: string,
  cid: string,
  author: profile,
  value: postRecord,
  labels: option<array<label>>,
  embeds: option<array<imageEmbed>>,
  indexedAt: string,
}

@tag("$type")
type recordEmbed = | @as("app.bsky.embed.record#view") Record({record: recordView})

type recordEmbedArgs = {
  rkey?: string,
  record: postRecord,
  author: profile,
  labels?: array<label>,
  embeds?: array<imageEmbed>,
}

let embedRecordView = ({?rkey, record, author, ?labels, ?embeds}: recordEmbedArgs) => Record({
  record: {
    tag: #"app.bsky.embed.record#viewRecord",
    uri: `at://${author.did}/app.bsky.feed.post/${rkey->Option.getOr("fake")}`,
    cid: fakeCid,
    author,
    value: record,
    labels,
    embeds,
    indexedAt: now(),
  },
})

@tag("$type")
type viewEmbed =
  | ...imageEmbed
  | ...recordEmbed
  | @as("app.bsky.embed.recordWithMedia#view")
  RecordWithMedia({media: imageEmbed, record: recordEmbed})

type postViewer

type postViewArgs = {
  rkey?: string,
  record: postRecord,
  author: profile,
  embed?: viewEmbed,
  replyCount?: float,
  repostCount?: float,
  likeCount?: float,
  viewer?: postViewer,
  labels?: array<label>,
}

type postView = {
  @as("$type") tag: [#"app.bsky.feed.defs#postView"],
  uri: string,
  cid: string,
  author: profile,
  record: postRecord,
  embed: option<viewEmbed>,
  replyCount: option<float>,
  repostCount: option<float>,
  likeCount: option<float>,
  indexedAt: string,
  viewer: option<postViewer>,
  labels: option<array<label>>,
}

let postView = (
  {
    ?rkey,
    record,
    author,
    ?embed,
    ?replyCount,
    ?repostCount,
    ?likeCount,
    ?viewer,
    ?labels,
  }: postViewArgs,
): postView => {
  tag: #"app.bsky.feed.defs#postView",
  uri: `at://${author.did}/app.bsky.feed.post/${rkey->Option.getOr("fake")}`,
  cid: fakeCid,
  author,
  record,
  embed,
  replyCount,
  repostCount,
  likeCount,
  indexedAt: now(),
  viewer,
  labels,
}

type replyArgs = {record: postRecord, author: profile, labels?: array<label>}
type followArgs = {author: profile, subjectDid: string, labels?: array<label>}

type followRecord = {
  @as("$type") tag: [#"app.bsky.graph.follow"],
  createdAt: string,
  subject: string,
}

type legacyNotification<'record> = {
  uri: string,
  cid: string,
  author: profile,
  reason: [#reply | #follow],
  reasonSubject?: string,
  record: 'record,
  isRead: bool,
  indexedAt: string,
  labels: option<array<label>>,
}

let replyNotification = ({record, author, ?labels}: replyArgs): legacyNotification<postRecord> => {
  uri: `at://${author.did}/app.bsky.feed.post/fake`,
  cid: fakeCid,
  author,
  reason: #reply,
  reasonSubject: `at://${author.did}/app.bsky.feed.post/fake-parent`,
  record,
  isRead: false,
  indexedAt: now(),
  labels,
}

let followNotification = ({author, subjectDid, ?labels}: followArgs): legacyNotification<
  followRecord,
> => {
  uri: `at://${author.did}/app.bsky.graph.follow/fake`,
  cid: fakeCid,
  author,
  reason: #follow,
  record: {tag: #"app.bsky.graph.follow", createdAt: now(), subject: subjectDid},
  isRead: false,
  indexedAt: now(),
  labels,
}

type generatorCreator = {...profile, @as("$type") tag: [#"app.bsky.actor.defs#profileView"]}
type creatorTag = {@as("$type") tag: [#"app.bsky.actor.defs#profileView"]}

@val @scope("Object")
external withCreatorTag: (@as(json`{}`) _, profile, creatorTag) => generatorCreator = "assign"

type generatorArgs = {creator: profile, displayName: string}

type generator = {
  @as("$type") tag: [#"app.bsky.feed.defs#generatorView"],
  uri: string,
  cid: string,
  did: string,
  creator: generatorCreator,
  displayName: string,
  indexedAt: string,
}

let generatorView = ({creator, displayName}: generatorArgs): generator => {
  tag: #"app.bsky.feed.defs#generatorView",
  uri: `at://${creator.did}/app.bsky.feed.generator/fake`,
  cid: fakeCid,
  did: "did:web:feeds.example.com",
  creator: withCreatorTag(creator, {tag: #"app.bsky.actor.defs#profileView"}),
  displayName,
  indexedAt: now(),
}

type starterPackArgs = {creator: profile, name: string}

type starterPackRecord = {
  @as("$type") tag: [#"app.bsky.graph.starterpack"],
  name: string,
  list: string,
  createdAt: string,
}

type starterPack = {
  @as("$type") tag: [#"app.bsky.graph.defs#starterPackViewBasic"],
  uri: string,
  cid: string,
  creator: profile,
  record: starterPackRecord,
  indexedAt: string,
}

let starterPackViewBasic = ({creator, name}: starterPackArgs): starterPack => {
  let createdAt = now()
  {
    tag: #"app.bsky.graph.defs#starterPackViewBasic",
    uri: `at://${creator.did}/app.bsky.graph.starterpack/fake`,
    cid: fakeCid,
    creator,
    record: {
      tag: #"app.bsky.graph.starterpack",
      name,
      list: `at://${creator.did}/app.bsky.graph.list/fake`,
      createdAt,
    },
    indexedAt: createdAt,
  }
}

// Synthetic fixtures constructed above satisfy these SDK view representations.
// Keep their exact object identity and optional fields rather than reconstruct
// them when passing to real moderation and rendering APIs.
external asProfile: profile => ProfileModeration.view = "%identity"
external asPost: postView => RescriptAtproto.PostView.t = "%identity"
external asGenerator: generator => RescriptAtproto.FeedView.t = "%identity"

external asStarterPack: starterPack => RescriptAtproto.StarterPackView.t<ProfileModeration.view> =
  "%identity"

type mockBuilders = {
  post: postArgs => postRecord,
  postView: postViewArgs => postView,
  embedRecordView: recordEmbedArgs => recordEmbed,
  imagesView: unit => imageEmbed,
  profileViewBasic: profileArgs => profile,
  actorViewerState: actorViewerArgs => actorViewer,
  replyNotification: replyArgs => legacyNotification<postRecord>,
  followNotification: followArgs => legacyNotification<followRecord>,
  generatorView: generatorArgs => generator,
  starterPackViewBasic: starterPackArgs => starterPack,
  label: labelArgs => label,
}

// Temporary compatibility for the two original TypeScript debug callers.
let mock = {
  post,
  postView,
  embedRecordView,
  imagesView,
  profileViewBasic,
  actorViewerState,
  replyNotification,
  followNotification,
  generatorView,
  starterPackViewBasic,
  label,
}
