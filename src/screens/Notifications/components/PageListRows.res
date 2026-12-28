module Types = GroupedNotificationTypes

type section = [#today | #earlier]

@tag("type")
type row =
  | @as("section") Section({key: string, section: section})
  | @as("notification")
  Notification({key: string, notification: Types.notificationView, hasDivider: bool})
  | @as("followersHeader") FollowersHeader({key: string})
  | @as("follower")
  Follower({key: string, notification: Types.notificationView, profile: Types.profile})
  | @as("loading") Loading({key: string})
  | @as("empty") Empty({key: string})
  | @as("error") Error({key: string})
  | @as("loadMoreError") LoadMoreError({key: string})

type placeholder = {isError: bool, isEmpty: bool}

let getPlaceholderRow = ({isError, isEmpty}: placeholder) =>
  if isError {
    Error({key: "error"})
  } else if isEmpty {
    Empty({key: "empty"})
  } else {
    Loading({key: "loading"})
  }

@get external rowKey: row => string = "key"
@get external id: Types.notificationView => string = "id"
@get external indexedAt: Types.notificationView => string = "indexedAt"
@get external isRead: Types.notificationView => bool = "isRead"

let precededByNotification = rows =>
  switch JsArray.at(rows, -1) {
  | Some(Notification(_)) => true
  | _ => false
  }

let addNotification = (rows, notification) =>
  rows
  ->Array.push(
    Notification({key: id(notification), notification, hasDivider: precededByNotification(rows)}),
  )
  ->ignore

let buildFollowerRows = notifications => {
  let rows = [FollowersHeader({key: "followersHeader"})]
  let seenDids = Set.make()
  let addFollower = (notification, profile) => {
    let did = ProfileModeration.did(profile)
    if !(seenDids->Set.has(did)) {
      seenDids->Set.add(did)->ignore
      rows
      ->Array.push(Follower({key: id(notification) ++ "-" ++ did, notification, profile}))
      ->ignore
    }
  }
  for notification of Array.asIterable(notifications) {
    switch notification {
    | Types.Follow({actors}) =>
      for profile of Array.asIterable(Types.asArray(actors)) {
        addFollower(notification, profile)
      }
    | FollowBack({actor}) => addFollower(notification, actor)
    | _ => addNotification(rows, notification)
    }
  }
  rows
}

let buildRows = (notifications, feed) =>
  if feed === #followers {
    buildFollowerRows(notifications)
  } else {
    let rows = []
    let hasToday = DateFns.isToday(Date.fromString(indexedAt(notifications[0]->Option.getOrThrow)))
    let addedEarlier = ref(false)
    if hasToday {
      rows->Array.push(Section({key: "section-today", section: #today}))->ignore
    }
    for notification of Array.asIterable(notifications) {
      if (
        hasToday &&
        !addedEarlier.contents &&
        !DateFns.isToday(Date.fromString(indexedAt(notification)))
      ) {
        rows->Array.push(Section({key: "section-earlier", section: #earlier}))->ignore
        addedEarlier := true
      }
      addNotification(rows, notification)
    }
    rows
  }

let isUnreadRow = row =>
  switch row {
  | Some(Notification({notification}) | Follower({notification})) => !isRead(notification)
  | _ => false
  }
