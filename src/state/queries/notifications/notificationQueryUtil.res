module Types = NotificationQueryTypes
module GroupedTypes = GroupedNotificationTypes
module Notification = RescriptAtproto.Notification
module Profile = ProfileModeration
module PostRecord = RescriptAtproto.PostRecord

@val external infinity: float = "Infinity"

let newestOrNegativeInfinity = value =>
  switch value {
  | Nullable.Value(value) => value
  | _ => -infinity
  }

@get external rawPostRecord: Types.notification => PostRecord.t<SdkRichText.facet> = "record"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: LexiconBindings.schema<PostRecord.t<SdkRichText.facet>> = "post"

let shouldFilterNotif = (notification, moderationOpts) => {
  let containsImperative = switch Moderation.profileLabels(Notification.author(notification)) {
  | Nullable.Value(labels) =>
    JsValue.isTruthy(JsArray.some(labels, Moderation.labelIsHideableOffense))
  | _ => false
  }
  if containsImperative {
    true
  } else if !JsValue.isTruthy(moderationOpts) {
    false
  } else {
    let opts = Option.getUnsafe(moderationOpts)
    if (
      Notification.reason(notification) === "subscribed-post" &&
      LexiconBindings.isType(postSchema, Notification.record(notification)) &&
      MutedWords.hasMutedWordInPost({
        mutedWords: MutedWords.mutedWords(MutedWords.preferences(opts)),
        text: PostRecord.text(rawPostRecord(notification)),
        facets: PostRecord.facets(rawPostRecord(notification)),
        outlineTags: PostRecord.tags(rawPostRecord(notification)),
        languages: PostRecord.langs(rawPostRecord(notification)),
        actor: Notification.author(notification),
      })
    ) {
      true
    } else {
      let following = switch Profile.viewer(Notification.author(notification)) {
      | Nullable.Value(viewer) => JsValue.isTruthy(Profile.following(viewer))
      | _ => false
      }
      if following {
        false
      } else {
        Profile.moderateNotification(notification, opts)->Profile.ui("contentList")->Profile.filter
      }
    }
  }
}

type fetchInput = {
  client: RescriptAtproto.Client.t,
  limit: float,
  moderationOpts: option<Profile.options>,
}

@get external client: fetchInput => RescriptAtproto.Client.t = "client"
@get external limit: fetchInput => float = "limit"
@get external moderationOpts: fetchInput => option<Profile.options> = "moderationOpts"
type response = {notifications: array<Types.notification>}
type params = {limit: float}
@obj external params: (~limit: float) => params = ""
@get external notifications: response => array<Types.notification> = "notifications"

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external listNotifications: RescriptAtproto.Client.method<params, response> = "listNotifications"

let fetchUnreadCheckPage = async input => {
  let client = client(input)
  let limit = limit(input)
  let moderationOpts = moderationOpts(input)
  let data = await RescriptAtproto.Client.call(client, listNotifications, params(~limit))
  {
    notifications: JsArray.filter(notifications(data), notif =>
      !shouldFilterNotif(notif, moderationOpts)
    ),
  }
}

@val @scope("Object")
external feedKeys: Types.newestUnreadAt => array<GroupedTypes.feed> = "keys"

@get_index
external rawFeedNewestAt: (Types.newestUnreadAt, GroupedTypes.feed) => Nullable.t<float> = ""

@set_index
external setFeedNewestAt: (Types.newestUnreadAt, GroupedTypes.feed, float) => unit = ""

let summarizeUnreadCheck = (notifications: array<Types.notification>, requestedAt) => {
  let newestUnreadAt = dict{
    "all": None,
    "people-i-follow": None,
    "followers": None,
    "conversations": None,
    "activity": None,
  }
  let feeds = feedKeys(newestUnreadAt)
  for notification of Array.asIterable(notifications) {
    if !Notification.notificationIsRead(notification) {
      let indexedAt = JsDate.parse(Notification.notificationIndexedAt(notification))
      for feed of feeds {
        if (
          indexedAt > newestOrNegativeInfinity(rawFeedNewestAt(newestUnreadAt, feed)) &&
            JsValue.isTruthy(Membership.isInGroupedFeed(feed, notification))
        ) {
          setFeedNewestAt(newestUnreadAt, feed, indexedAt)
        }
      }
    }
  }
  {Types.requestedAt, newestUnreadAt}
}

@module("#/env") external isNative: bool = "IS_NATIVE"
external copiedNewestAt: dict<unknown> => Types.newestUnreadAt = "%identity"
external copiedCheck: dict<unknown> => Types.unreadCheck = "%identity"

let copyNewestAt = newestAt =>
  if isNative {
    JsObject.copy(newestAt)
  } else {
    let target = dict{}
    JsObject.copyOwnEnumerableTo(target, newestAt)
    copiedNewestAt(target)
  }

@val @scope("Object") external objectKeys: Types.newestUnreadAt => array<string> = "keys"

let markUnreadCheckSeen = (check, seenAt) =>
  if !JsValue.isTruthy(check) {
    check
  } else {
    let check = Nullable.getUnsafe(check)
    let newestUnreadAt = copyNewestAt(Types.newestUnreadAt(check))
    for key of objectKeys(newestUnreadAt) {
      if newestOrNegativeInfinity(Types.keyNewestAt(newestUnreadAt, key)) < seenAt {
        Types.setKeyNewestAt(newestUnreadAt, key, None)
      }
    }
    Nullable.make(
      if isNative {
        JsObject.copyWithOverrides(check, {"newestUnreadAt": newestUnreadAt})
      } else {
        let target = dict{}
        JsObject.copyOwnEnumerableTo(target, check)
        JsObject.defineProperty(
          target,
          JsObject.String("newestUnreadAt"),
          {
            value: JsValue.toUnknown(newestUnreadAt),
            enumerable: true,
            configurable: true,
            writable: true,
          },
        )->ignore
        copiedCheck(target)
      },
    )
  }
