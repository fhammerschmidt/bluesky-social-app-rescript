module Client = RescriptAtproto.Client
module Blob = RescriptAtproto.BlobRef

type meta = {
  url: string,
  title: Nullable.t<string>,
  description: Nullable.t<string>,
  image: Nullable.t<string>,
}

@get external image: meta => string = "image"

type externalData = {
  @as("$type") tag: [#"app.bsky.embed.external#external"],
  title: string,
  description: string,
  uri: string,
  thumb: option<Blob.t>,
}

type embed = {@as("$type") tag: [#"app.bsky.embed.external"], @as("external") data: externalData}

type record = {
  @as("$type") tag: [#"app.bsky.actor.status"],
  createdAt: string,
  status: [#"app.bsky.actor.status#live"],
  durationMinutes: float,
  embed: option<embed>,
}

type result = {record: record, image: Nullable.t<string>}
// Widen the constructed record for the original native object spread. It
// may acquire additional own fields while the PDS write is in flight.
external externalDataFields: externalData => dict<unknown> = "%identity"

type embedView = {
  @as("$type") tag: [#"app.bsky.embed.external#view"],
  @as("external") data: dict<unknown>,
}

type statusView = {
  @as("$type") tag: [#"app.bsky.actor.defs#statusView"],
  status: [#"app.bsky.actor.status#live"],
  isActive: bool,
  expiresAt: string,
  embed: option<embedView>,
  record: record,
}

type shadowUpdate = {status: statusView}

type getParams = {repo: string, collection: string, rkey: string}
type existing = {cid: Nullable.t<string>}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external getRecord: Client.method<getParams, existing> = "getRecord"

type putParams = {
  repo: string,
  collection: string,
  rkey: string,
  record: record,
  swapRecord: Null.t<string>,
}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external putRecord: Client.method<putParams, unknown> = "putRecord"

@module("#/lib/xrpc-error")
external matchError: (unknown, Client.method<putParams, unknown>) => option<[#InvalidSwap]> =
  "matchXrpcError"

type uploadResult = {blob: Blob.t}

@module("#/lib/api")
external upload: (Client.t, string, string) => promise<uploadResult> = "uploadBlob"

@module("#/lib/api/resolve")
external imageToThumb: string => promise<option<MediaImageTypes.composerImage>> = "imageToThumb"

@module("#/state/cache/profile-shadow")
external updateProfileShadow: (Bindings.ReactQuery.client, string, shadowUpdate) => unit =
  "updateProfileShadow"

type details = {
  url: Nullable.t<string>,
  image: Nullable.t<string>,
  safeMessage: Bindings.JsPromise.reason,
}

type logger
@get external logger: PostUi.analytics => logger = "logger"
@send external log: (logger, string, details) => unit = "error"
type continuation = {upsert: unit => promise<unit>, result: unit => result}

@module("./liveStatusUpsertNative")
external createMutation: (
  unit => BadgeUi.account,
  unit => bool,
  unit => promise<option<MediaImageTypes.composerImage>>,
  MediaImageTypes.composerImage => promise<uploadResult>,
  Bindings.JsPromise.reason => unit,
  (BadgeUi.account, option<Blob.t>) => continuation,
) => unit => promise<result> = "createLiveStatusMutation"

@module("#/state/session") external usePdsClient: unit => Client.t = "usePdsClient"
