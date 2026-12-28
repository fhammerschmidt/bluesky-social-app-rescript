module Types = GroupedNotificationTypes
module Aggregate = NotificationAggregateKinds
module Profile = NotificationProfileKinds
module Post = NotificationPostKinds
module Style = NativeStyle

// This projection is only called from cases proven to have the corresponding
// raw tag and record shape. Keep the original API notification object, rather
// than rebuilding it and losing identity/open record fields.
external group: Types.notificationView => Types.groupNotification = "%identity"

module NotificationRow = {
  @react.component
  let make = (~notification: Types.notificationView) =>
    switch notification {
    | Like(_) => <Aggregate.LikeRow notification={group(notification)} />
    | MultiPostLike(_) => <Aggregate.MultiPostLikeRow notification />
    | MultiPostRepost(_) => <Aggregate.MultiPostRepostRow notification />
    | MultiPostLikeViaRepost(_) => <Aggregate.MultiPostLikeViaRepostRow notification />
    | MultiPostRepostViaRepost(_) => <Aggregate.MultiPostRepostViaRepostRow notification />
    | Repost(_) => <Aggregate.RepostRow notification={group(notification)} />
    | LikeViaRepost(_) => <Aggregate.LikeViaRepostRow notification={group(notification)} />
    | RepostViaRepost(_) => <Aggregate.RepostViaRepostRow notification={group(notification)} />
    | GeneratorLike(_) => <Aggregate.GeneratorLikeRow notification={group(notification)} />
    | SubscribedPost(_) => <Aggregate.SubscribedPostRow notification={group(notification)} />
    | Reply({post, parent, id, isRead, indexedAt}) =>
      <Post.PostRow mode=Reply post parent={Some(parent)} id isRead indexedAt />
    | Quote({post, ?parent, id, isRead, indexedAt}) =>
      <Post.PostRow mode=Quote post parent id isRead indexedAt />
    | Mention({post, ?parent, id, isRead, indexedAt}) =>
      <Post.PostRow mode=Mention post parent id isRead indexedAt />
    | Follow(_) => <Profile.FollowRow notification={group(notification)} />
    | FollowBack({actor, ?starterPack, id, isRead, indexedAt}) =>
      <Profile.FollowBackRow actor starterPack id isRead indexedAt />
    | Verified({actor, id, isRead, indexedAt}) =>
      <Profile.VerificationRow mode=Verified actor id isRead indexedAt />
    | Unverified({actor, id, isRead, indexedAt}) =>
      <Profile.VerificationRow mode=Unverified actor id isRead indexedAt />
    | StarterPackJoined({actor, starterPack, id, isRead, indexedAt}) =>
      <Profile.StarterPackJoinedRow actor starterPack id isRead indexedAt />
    | ContactMatch({actor, id, isRead, indexedAt}) =>
      <Profile.ContactMatchRow actor id isRead indexedAt />
    }
}

@react.component
let make = (~notification, ~hasDivider=false) => {
  let theme = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      hasDivider && RowBorders.showRowBorders
        ? Style.Array([RescriptUi.borderT, Style.Object(theme.atoms.border_contrast_low)])
        : Style.False,
    ])}
  >
    <NotificationRow notification />
  </NativeView>
}

let \"NotificationItem" = make
let \"FollowedYouHeader" = NotificationFollowerKinds.FollowedYouHeaderView.make
let \"FollowerNotification" = NotificationFollowerKinds.make
let \"LoadingSkeleton" = LoadingSkeleton.make
let isFollowerNotification = NotificationFollowerKinds.isFollowerNotification
let getFollowers = NotificationFollowerKinds.getFollowers
