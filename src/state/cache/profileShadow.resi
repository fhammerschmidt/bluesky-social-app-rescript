type patch = {
  followingUri?: Nullable.t<string>,
  muted?: Nullable.t<bool>,
  mutedOnlyReposts?: Nullable.t<bool>,
  blockingUri?: Nullable.t<string>,
  activitySubscription?: Nullable.t<ProfileModeration.activitySubscription>,
  verification?: Nullable.t<ProfileModeration.verification>,
  status?: Nullable.t<LiveStatusTypes.status>,
}

// The JS Partial<ProfileShadow> ABI distinguishes a missing key from an own
// key with value undefined (clear). A typed optional Nullable record literal
// boxes Some(undefined); these required foreign fields retain the raw value.
@obj external followingPatch: (~followingUri: Nullable.t<string>) => patch = ""
@obj external blockingPatch: (~blockingUri: Nullable.t<string>) => patch = ""
@obj external mutedPatch: (~muted: Nullable.t<bool>) => patch = ""

@obj
external verificationPatch: (~verification: Nullable.t<ProfileModeration.verification>) => patch =
  ""

type feedItem = {post: RescriptAtproto.PostView.t}
type feedSlice = {items: array<feedItem>}
type feedPage = {slices: array<feedSlice>}
type updateEvent = {did: string, shadow: patch}

let listenProfileShadowUpdate: (updateEvent => unit) => unit => unit
let useProfileShadow: ProfileModeration.view => ProfileModeration.view
let useMaybeProfileShadow: Nullable.t<ProfileModeration.view> => Nullable.t<ProfileModeration.view>
let useApplyProfileShadow: unit => ProfileModeration.view => ProfileModeration.view
let usePostAuthorShadowFilter: Nullable.t<array<feedPage>> => array<string>
let updateProfileShadow: (ReactQuery.client, string, patch) => unit
let isProfileShadowApplied: (ProfileModeration.view, patch) => bool
let mergeShadow: (ProfileModeration.view, patch) => ProfileModeration.view
