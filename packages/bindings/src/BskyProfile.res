// Open profile records can contain additional fields; update the original object.
type strongRef = {uri: string, cid: string}

type record = {
  mutable avatar?: RescriptAtproto.BlobRef.t,
  mutable banner?: RescriptAtproto.BlobRef.t,
  mutable description?: string,
  mutable pinnedPost?: strongRef,
  mutable links?: array<strongRef>,
  mutable pronouns?: string,
  mutable displayName?: string,
  mutable createdAt?: string,
}

@module("@bsky/sdk")
external upsertProfile: RescriptAtproto.Client.method<
  Nullable.t<record> => promise<record>,
  unknown,
> = "upsertProfile"

@set external setAvatar: (record, RescriptAtproto.BlobRef.t) => unit = "avatar"

@set
external setJoinedViaStarterPack: (record, strongRef) => unit = "joinedViaStarterPack"

// The SDK also accepts a synchronous record updater without an extra await.
@module("@bsky/sdk")
external upsertProfileSync: RescriptAtproto.Client.method<Nullable.t<record> => record, unit> =
  "upsertProfile"
