module Types = GroupedNotificationTypes

type loadedPage = {...Types.page<Types.notificationView>, requestedAt: float}
type data = {pages: array<loadedPage>, pageParams: array<option<string>>}
type selectArgs = {...Moderate.notificationModerationArgs, seenAtMs: option<float>}
let selectNotifications: (data, selectArgs) => data
let id: Types.notificationView => string
let copyRead: (Types.notificationView, bool) => Types.notificationView
