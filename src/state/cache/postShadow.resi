type edit = {
  cid: RescriptAtproto.Identifiers.cidString,
  record: unknown,
  editedAt: string,
  embed: unknown,
}

// These are independent optimistic patch fields, not mutually exclusive
// states. Presence of an own/ inherited key and its raw value are significant.
type patch = {
  likeUri?: Nullable.t<string>,
  repostUri?: Nullable.t<string>,
  isDeleted?: bool,
  embed?: unknown,
  pinned?: bool,
  optimisticReplyCount?: Nullable.t<float>,
  bookmarked?: Nullable.t<bool>,
  edit?: Nullable.t<edit>,
}

// Own undefined clears the raw JS shadow field; the optional Nullable record
// representation would box it. These are required foreign ABI fields.
@obj external likePatch: (~likeUri: Nullable.t<string>) => patch = ""
@obj external repostPatch: (~repostUri: Nullable.t<string>) => patch = ""

// The unboxed variant needs a recognized object representation. Only this
// module can construct the private raw shadow view from a complete SDK post.
type shadowedPost = private {uri: string}
external asPostView: shadowedPost => RescriptAtproto.PostView.t = "%identity"

@unboxed
type shadowed = Tombstone(Symbol.t) | Post(shadowedPost)

let \"POST_TOMBSTONE": Symbol.t
let dangerousGetPostShadow: RescriptAtproto.PostView.t => Nullable.t<patch>
let getShadowedPost: RescriptAtproto.PostView.t => shadowed
let usePostShadow: RescriptAtproto.PostView.t => shadowed
let getShadowedPostRecord: (shadowedPost, 'record) => 'record
let updatePostShadow: (ReactQuery.client, string, patch) => unit
