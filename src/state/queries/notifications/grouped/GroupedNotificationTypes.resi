type feed = [#all | #"people-i-follow" | #conversations | #followers | #activity]

type page<'notification> = {
  cursor?: string,
  seenAt?: string,
  notifications: array<'notification>,
  newestAt?: float,
}

let isNonEmpty: array<'item> => bool
