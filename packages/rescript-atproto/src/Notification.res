// Structural projection of a listNotifications response; the caller owns the profile view type.
type t<'profile>
@get external reason: t<'profile> => string = "reason"
@get external author: t<'profile> => 'profile = "author"
@get external record: t<'profile> => unknown = "record"
@get external notificationIndexedAt: t<'profile> => string = "indexedAt"
@get external notificationIsRead: t<'profile> => bool = "isRead"

// Grouped notification response item.
type group
@get external indexedAt: group => string = "indexedAt"

// The grouped API's original response, including views and unknown group kinds.
type response
@get external relatedViews: response => Nullable.t<array<unknown>> = "relatedViews"
@get external groups: response => array<group> = "groups"
@get external cursor: response => Nullable.t<string> = "cursor"
@get external seenAt: response => Nullable.t<string> = "seenAt"
@get external kind: group => unknown = "kind"
@get external id: group => string = "id"
@get external isRead: group => bool = "isRead"
@get external count: group => float = "count"
