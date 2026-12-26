type markInput = {seenAt: Date.t}
type api = {markAllRead: markInput => promise<unit>}
type props = {children?: React.element}

let make: React.component<props>
let \"Provider": React.component<props>
let useUnreadNotifications: unit => string
let useLastUnreadCheck: unit => Nullable.t<NotificationQueryTypes.unreadCheck>
let useUnreadNotificationsApi: unit => api
