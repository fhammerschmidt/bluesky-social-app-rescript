// The reason declared by the push payload contract. The native payload reader
// forwards the raw reason unchanged, including future server values.
type reason = [
  | #like
  | #repost
  | #follow
  | #mention
  | #reply
  | #quote
  | #"chat-message"
  | #"chat-reaction"
  | #"chat-added-to-group"
  | #"chat-removed-from-group"
  | #"chat-join-request-rejected"
  | #"starterpack-joined"
  | #"like-via-repost"
  | #"repost-via-repost"
  | #verified
  | #unverified
  | #"subscribed-post"
  | #"moderation-inbox"
]

type openApp = {reason: reason, causedBoot: bool}
type requestContext = [#StartOnboarding | #AfterOnboarding | #Login | #Home]
type request = {context: requestContext, status: ExpoNotifications.permissionStatus}
type bundleExpand = {notificationType: NotificationQueryTypes.notificationType, authorCount: float}
type tabDisplayReason = [#focus | #tap | #swipe]
type tabDisplayed = {tab: GroupedNotificationTypes.feed, index: float, reason: tabDisplayReason}

type refreshReason = [
  | #pullToRefresh
  | #softReset
  | #pill
  | #focus
  | #significantReturn
  | #pushOpened
]

type refresh = {tab: GroupedNotificationTypes.feed, reason: refreshReason}
type impression = {tab: GroupedNotificationTypes.feed}
type press = {tab: GroupedNotificationTypes.feed, shownMs: float}
type hideReason = [#pressed | #left | #refreshed | #gone]
type hide = {tab: GroupedNotificationTypes.feed, reason: hideReason, shownMs: float}
