let postsInPost: (
  RescriptAtproto.AtUri.t,
  RescriptAtproto.PostView.t,
) => Iterable.t<RescriptAtproto.PostView.t>

let postsInItem: (
  RescriptAtproto.AtUri.t,
  FeedApiTypes.item,
) => Iterable.t<RescriptAtproto.PostView.t>

let profilesInItem: (string, FeedApiTypes.item) => Iterable.t<ProfileModeration.view>
