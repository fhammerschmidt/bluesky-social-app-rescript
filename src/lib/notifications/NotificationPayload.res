module Expo = ExpoNotifications
module Uri = RescriptAtproto.AtUri

type payload
// Native response data is an open JS value. Preserve its identity after the
// original truthiness/reason check, rather than rebuilding the payload.
external fromNative: unknown => payload = "%identity"
@get external rawReason: unknown => unknown = "reason"
@get external reason: payload => string = "reason"
@get external metricReason: payload => NotificationMetricPayloads.reason = "reason"
@get external recipientDid: payload => string = "recipientDid"
@get external convoId: payload => string = "convoId"
@get external uri: payload => string = "uri"
@get external subject: payload => string = "subject"

let isChatNotificationPayload = payload => String.startsWith(reason(payload), "chat-")
let isModerationNotificationPayload = payload => reason(payload) === "moderation-inbox"
external moderationPayload: payload => ModerationPush.payload = "%identity"
external fromModeration: ModerationPush.payload => payload = "%identity"

let moderationDestination = payload => {
  let {name, params} = ModerationPush.moderationPushDestination(payload)
  ({name: (name :> string), params}: NavigationActionTypes.destination<ModerationPush.params>)
}

type classification = Moderation(ModerationPush.payload) | Chat(payload) | Ordinary(payload)

let classify = payload =>
  if isModerationNotificationPayload(payload) {
    Moderation(moderationPayload(payload))
  } else if isChatNotificationPayload(payload) {
    Chat(payload)
  } else {
    Ordinary(payload)
  }

let getPushData = (request: Expo.request) =>
  switch request.trigger {
  | Nullable.Value(trigger)
    if typeof(trigger) === #object &&
    JsObject.hasProperty(trigger, "type") &&
    Expo.triggerType(trigger) === "push" =>
    AppEnv.isIos
      ? Expo.triggerPayload(trigger)->Nullable.toOption
      : Expo.contentData(request.content)->Nullable.toOption
  | _ => None
  }

let getNotificationPayload = notification => {
  let request = Expo.request(notification)
  switch getPushData(request) {
  | Some(data) =>
    let payload = fromNative(data)
    if reason(payload) === "moderation-inbox" {
      switch ModerationPush.parseModerationPush(data) {
      | Null.Value(payload) => Null.make(fromModeration(payload))
      | Null => Null.null
      }
    } else if JsValue.isTruthy(data) {
      if JsValue.isTruthy(reason(payload)) {
        Null.make(payload)
      } else {
        NotificationLogger.debug(
          NotificationLogger.logger,
          "getNotificationPayload: received unknown payload",
          {"payload": data, "identifier": request.identifier},
        )
        Null.null
      }
    } else {
      Null.null
    }
  | None => Null.null
  }
}

let shouldDismissPresented = request =>
  switch getPushData(request) {
  | Some(data) if JsValue.isTruthy(data) && typeof(rawReason(data)) === #string =>
    reason(fromNative(data)) !== "moderation-inbox"
  | _ => false
  }

let postURL = uri =>
  if Uri.collection(uri) === "app.bsky.feed.post" {
    "/profile/" ++ Uri.host(uri) ++ "/post/" ++ Uri.rkey(uri)
  } else {
    "/notifications"
  }

let notificationToURL = payload =>
  switch payload {
  | Nullable.Value(payload) =>
    switch reason(payload) {
    | "like" | "repost" | "like-via-repost" | "repost-via-repost" =>
      Null.make(postURL(Uri.make(subject(payload))))
    | "reply" | "quote" | "mention" | "subscribed-post" =>
      Null.make(postURL(Uri.make(uri(payload))))
    | "follow" | "starterpack-joined" => Null.make("/profile/" ++ Uri.host(Uri.make(uri(payload))))
    | "verified" | "unverified" => Null.make("/notifications")
    // Chat notifications are handled separately; unknown reasons do nothing.
    | _ => Null.null
    }
  | _ => Null.null
  }

/** Cached when a tapped notification belongs to a different account. */
let storedAccountSwitchPayload = ref(None)

let storePayloadForAccountSwitch = payload => storedAccountSwitchPayload := payload

let takeStoredModerationPush = did =>
  switch storedAccountSwitchPayload.contents {
  | Some(payload)
    if JsValue.isTruthy(payload) &&
    isModerationNotificationPayload(payload) &&
    Some(recipientDid(payload)) === did =>
    storedAccountSwitchPayload := None
    Some(moderationPayload(payload))
  | _ => None
  }

let takeForAccount = (did, isNavigationReady) =>
  switch storedAccountSwitchPayload.contents {
  | Some(payload)
    if JsValue.isTruthy(payload) &&
    (isChatNotificationPayload(payload) ||
    (isModerationNotificationPayload(payload) && isNavigationReady())) &&
    did === Some(recipientDid(payload)) =>
    storedAccountSwitchPayload := None
    Some(payload)
  | _ => None
  }
