let moderateAtmosphereContent: (
  AtmosphereContent.content,
  Bindings.ProfileModeration.options,
) => Bindings.ProfileModeration.decision

let isModerationHidden: Bindings.ProfileModeration.ui => bool
let isActorHidden: (Bindings.ProfileModeration.view, Bindings.ProfileModeration.options) => bool

let moderatePostContent: (
  AtmosphereContent.postContent,
  Bindings.ProfileModeration.options,
) => Bindings.ProfileModeration.decision
