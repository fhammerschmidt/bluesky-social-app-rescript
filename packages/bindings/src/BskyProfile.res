// Open profile records can contain additional fields; update the original object.
type record = {
  mutable avatar?: RescriptAtproto.BlobRef.t,
  mutable displayName?: string,
  mutable createdAt?: string,
}

@module("@bsky/sdk")
external upsertProfile: RescriptAtproto.Client.method<
  Nullable.t<record> => promise<record>,
  unknown,
> = "upsertProfile"

@set external setAvatar: (record, RescriptAtproto.BlobRef.t) => unit = "avatar"

type starterPackReference = {uri: string, cid: string}

@set
external setJoinedViaStarterPack: (record, starterPackReference) => unit = "joinedViaStarterPack"

// The SDK also accepts a synchronous record updater without an extra await.
@module("@bsky/sdk")
external upsertProfileSync: RescriptAtproto.Client.method<Nullable.t<record> => record, unit> =
  "upsertProfile"
