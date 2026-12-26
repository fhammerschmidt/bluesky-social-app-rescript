let groupedReasons = Set.fromArray([
  "like",
  "repost",
  "follow",
  "mention",
  "reply",
  "quote",
  "starterpack-joined",
  "verified",
  "unverified",
  "like-via-repost",
  "repost-via-repost",
  "subscribed-post",
  "contact-match",
])

let conversationReasons = Set.fromArray(["reply", "quote", "mention"])

// Unknown reasons stay out of every feed; an unknown raw JS feed still falls through.
let isInGroupedFeed = (
  feed: GroupedNotificationTypes.feed,
  notification: RescriptAtproto.Notification.t<ProfileModeration.view>,
) => {
  let reason = RescriptAtproto.Notification.reason(notification)
  if !(groupedReasons->Set.has(reason)) {
    Some(false)
  } else {
    switch (feed :> string) {
    | "all" => Some(true)
    | "people-i-follow" =>
      Some(
        switch ProfileModeration.viewer(RescriptAtproto.Notification.author(notification)) {
        | Nullable.Value(viewer) => JsValue.isTruthy(ProfileModeration.following(viewer))
        | _ => false
        },
      )
    | "followers" => Some(reason === "follow")
    | "conversations" => Some(conversationReasons->Set.has(reason))
    | "activity" => Some(reason === "subscribed-post")
    | _ => None
    }
  }
}
