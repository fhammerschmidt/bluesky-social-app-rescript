module Types = NotificationQueryTypes

type fetchInput = {
  client: RescriptAtproto.Client.t,
  limit: float,
  moderationOpts: option<ProfileModeration.options>,
}

type response = {notifications: array<Types.notification>}
let fetchUnreadCheckPage: fetchInput => promise<response>
let summarizeUnreadCheck: (array<Types.notification>, float) => Types.unreadCheck
let markUnreadCheckSeen: (Nullable.t<Types.unreadCheck>, float) => Nullable.t<Types.unreadCheck>
let shouldFilterNotif: (Types.notification, option<ProfileModeration.options>) => bool
