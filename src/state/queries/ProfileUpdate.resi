@unboxed
type updates = Update(BskyProfile.record => BskyProfile.record) | Values(BskyProfile.record)

type checkCommitted = (Nullable.t<ProfileModeration.view>, JsPromise.reason) => bool

type params = {
  profile: ProfileModeration.view,
  updates: updates,
  newUserAvatar: Nullable.t<MediaImageTypes.imageMeta>,
  newUserBanner: Nullable.t<MediaImageTypes.imageMeta>,
  checkCommitted?: checkCommitted,
}

let useProfileUpdateMutation: unit => ReactQuery.variableMutationResult<params, unit>
