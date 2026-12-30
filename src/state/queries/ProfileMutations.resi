type followLogContext = ProfileMetricPayloads.followContext

type toggle<'state> = (unit => promise<'state>, unit => promise<'state>)

let useProfileFollowMutationQueue: (
  ProfileModeration.view,
  followLogContext,
  option<float>,
  option<string>,
) => toggle<option<string>>

let useProfileMuteMutationQueue: ProfileModeration.view => toggle<option<bool>>
let useProfileMuteRepostsMutationQueue: ProfileModeration.view => toggle<bool>
let useProfileBlockMutationQueue: ProfileModeration.view => toggle<option<string>>
