let moderateAtmosphereContent: (
  AtmosphereContent.content,
  ProfileModeration.options,
) => ProfileModeration.decision

let isModerationHidden: ProfileModeration.ui => bool
let isActorHidden: (ProfileModeration.view, ProfileModeration.options) => bool

let moderatePostContent: (
  AtmosphereContent.postContent,
  ProfileModeration.options,
) => ProfileModeration.decision
