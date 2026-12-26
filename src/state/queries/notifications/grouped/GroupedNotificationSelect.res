module Types = GroupedNotificationTypes

type loadedPage = {...Types.page<Types.notificationView>, requestedAt: float}
type data = {pages: array<loadedPage>, pageParams: array<option<string>>}
type selectArgs = {...Moderate.notificationModerationArgs, seenAtMs: option<float>}
type cached = {args: selectArgs, notifications: array<Types.notificationView>}
let selectCache: WeakMap.t<loadedPage, cached> = WeakMap.make()

@module("#/env") external isNative: bool = "IS_NATIVE"
@get external seenAtMs: selectArgs => option<float> = "seenAtMs"
@get external rawSeenAtMs: selectArgs => float = "seenAtMs"
@get external indexedAt: Types.notificationView => string = "indexedAt"
@get external isRead: Types.notificationView => bool = "isRead"
@get external id: Types.notificationView => string = "id"
@get external notifications: loadedPage => array<Types.notificationView> = "notifications"
@get external pages: data => array<loadedPage> = "pages"
@get external rawModerationOpts: selectArgs => option<ProfileModeration.options> = "moderationOpts"
@get external rawHiddenReplies: selectArgs => Set.t<string> = "hiddenReplyUris"

// Native Object.assign and web data spread have different evaluation orders.
external copiedNotification: dict<unknown> => Types.notificationView = "%identity"
external copiedPage: dict<unknown> => loadedPage = "%identity"
external copiedData: dict<unknown> => data = "%identity"

let defineData = (target, key, value) =>
  JsObject.defineProperty(
    target,
    JsObject.String(key),
    {value: JsValue.toUnknown(value), enumerable: true, configurable: true, writable: true},
  )->ignore

let copyRead = (notification, isRead) => {
  if isNative {
    JsObject.copyWithOverrides(notification, {"isRead": isRead})
  } else {
    let target = dict{}
    JsObject.copyOwnEnumerableTo(target, notification)
    defineData(target, "isRead", isRead)
    copiedNotification(target)
  }
}

let selectNotification = (notification, args: selectArgs) => {
  let moderated = Moderate.moderateNotification(
    notification,
    args :> Moderate.notificationModerationArgs,
  )
  if !JsValue.isTruthy(moderated) || seenAtMs(args) === None {
    moderated
  } else {
    let moderated = Option.getUnsafe(moderated)
    let read = Date.fromString(indexedAt(moderated))->Date.getTime < rawSeenAtMs(args)
    read === isRead(moderated) ? Some(moderated) : Some(copyRead(moderated, read))
  }
}

let getSelectedPage = (page, args) => {
  let cached = JsMap.weakGetRaw(selectCache, page)
  if (
    !JsValue.isTruthy(cached) ||
    rawModerationOpts(Nullable.getUnsafe(cached).args) !== rawModerationOpts(args) ||
    rawHiddenReplies(Nullable.getUnsafe(cached).args) !== rawHiddenReplies(args) ||
    seenAtMs(Nullable.getUnsafe(cached).args) !== seenAtMs(args)
  ) {
    let next = {
      args,
      notifications: JsArray.flatMap(notifications(page), notification => {
        let selected = selectNotification(notification, args)
        JsValue.isTruthy(selected) ? [Option.getUnsafe(selected)] : []
      }),
    }
    selectCache->WeakMap.set(page, next)->ignore
    next
  } else {
    Nullable.getUnsafe(cached)
  }
}

// Keep first-seen cross-page dedup outside the per-page moderation cache. A
// cached later page can regain a notification after an earlier page disappears.
let selectNotifications = (data, args) => {
  let seenIds = Set.make()
  let selectedPages = () =>
    JsArray.map(pages(data), page => {
      let cached = getSelectedPage(page, args)
      let unique = () =>
        JsArray.filter(cached.notifications, notification => {
          if seenIds->Set.has(id(notification)) {
            false
          } else {
            seenIds->Set.add(id(notification))->ignore
            true
          }
        })
      if isNative {
        JsObject.copyWithOverrides(page, {"notifications": unique()})
      } else {
        let target = dict{}
        JsObject.copyOwnEnumerableTo(target, page)
        defineData(target, "notifications", unique())
        copiedPage(target)
      }
    })
  if isNative {
    JsObject.copyWithOverrides(data, {"pages": selectedPages()})
  } else {
    let target = dict{}
    JsObject.copyOwnEnumerableTo(target, data)
    defineData(target, "pages", selectedPages())
    copiedData(target)
  }
}
