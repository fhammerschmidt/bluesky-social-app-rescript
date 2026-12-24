type externalView
@get external author: RescriptAtproto.PostView.t => ProfileModeration.view = "author"

@get @return(nullable)
external externalLabels: externalView => option<array<ProfileModeration.label>> = "labels"

@get external blur: ProfileModeration.ui => bool = "blur"

@module("@bsky/sdk/moderation")
external moderatePost: (
  RescriptAtproto.PostView.t,
  ProfileModeration.options,
) => ProfileModeration.decision = "moderatePost"

@module("@bsky/sdk/moderation")
external moderateExternal: (externalView, ProfileModeration.options) => ProfileModeration.decision =
  "moderateViewExternal"
