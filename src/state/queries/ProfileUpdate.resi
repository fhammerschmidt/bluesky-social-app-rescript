@unboxed
type updates = Update(BskyProfile.record => BskyProfile.record) | Values(BskyProfile.record)

type checkCommitted = (Nullable.t<ProfileModeration.view>, JsPromise.reason) => bool

type params = {
  profile: ProfileModeration.view,
  updates: updates,
  newUserAvatar?: Null.t<MediaImageTypes.imageMeta>,
  newUserBanner?: Null.t<MediaImageTypes.imageMeta>,
  checkCommitted?: checkCommitted,
}

let useProfileUpdateMutation: unit => ReactQuery.variableMutationResult<params, unit>
