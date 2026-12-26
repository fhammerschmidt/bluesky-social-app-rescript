type notification = RescriptAtproto.Notification.t<ProfileModeration.view>

type newestUnreadAt = dict<option<float>>

type unreadCheck = {
  requestedAt: float,
  newestUnreadAt: newestUnreadAt,
}

@get external requestedAt: unreadCheck => float = "requestedAt"
@get external newestUnreadAt: unreadCheck => newestUnreadAt = "newestUnreadAt"

@get_index
external feedNewestAt: (newestUnreadAt, GroupedNotificationTypes.feed) => option<float> = ""

@get_index external keyNewestAt: (newestUnreadAt, string) => Nullable.t<float> = ""
@set_index external setKeyNewestAt: (newestUnreadAt, string, option<float>) => unit = ""

type notificationType = [
  | #"starterpack-joined"
  | #"post-like"
  | #repost
  | #mention
  | #reply
  | #quote
  | #follow
  | #"feedgen-like"
  | #verified
  | #unverified
  | #"like-via-repost"
  | #"repost-via-repost"
  | #"subscribed-post"
  | #"contact-match"
  | #unknown
]
