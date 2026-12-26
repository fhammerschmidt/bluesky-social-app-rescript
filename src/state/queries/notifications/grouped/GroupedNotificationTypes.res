// The feeds supported by getGroupedNotifications.
type feed = [#all | #"people-i-follow" | #conversations | #followers | #activity]

type page<'notification> = {
  cursor?: string,
  seenAt?: string,
  notifications: array<'notification>,
  newestAt?: float,
}

let isNonEmpty = items => JsArray.rawLength(items) > 0.0
