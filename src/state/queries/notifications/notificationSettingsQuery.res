type name = [
  | #like
  | #quote
  | #reply
  | #follow
  | #repost
  | #mention
  | #verified
  | #unverified
  | #likeViaRepost
  | #subscribedPost
  | #repostViaRepost
  | #starterpackJoined
  | #chat
  | #chatRequest
]

// These SDK preferences are open records, copied without losing extension fields.
type preference = dict<unknown>
type settings
type update = dict<preference>
type queryOptions = {enabled?: bool}
type settingsQuery = ReactQuery.queryResultWithError<settings>
type mutation = ReactQuery.variableMutationResult<update, unit>

@get_index external getPreference: (settings, name) => option<preference> = ""
@get external enabled: queryOptions => option<bool> = "enabled"
@get external chatUpdate: update => option<preference> = "chat"
@get external chatRequestUpdate: update => option<preference> = "chatRequest"

type appPreferences
type chatPreferences = {chat: preference, chatRequest: preference}
type appResponse = {preferences: appPreferences}
type chatResponse = {preferences: chatPreferences}

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external getAppPreferences: RescriptAtproto.Client.method<unit, appResponse> = "getPreferences"

@module("#/lexicons") @scope(("chat", "bsky", "notification"))
external getChatPreferences: RescriptAtproto.Client.method<unit, chatResponse> = "getPreferences"

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external putAppPreferences: RescriptAtproto.Client.method<settings, unit> = "putPreferencesV2"

@module("#/lexicons") @scope(("chat", "bsky", "notification"))
external putChatPreferences: RescriptAtproto.Client.method<settings, unit> = "putPreferences"

@module("#/env") external isNative: bool = "IS_NATIVE"
external settingsFromFields: dict<unknown> => settings = "%identity"
external settingsFromChat: chatPreferences => settings = "%identity"
@val @scope("Object") external settingsKeys: settings => array<string> = "keys"

type log = {message: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, log) => unit = "error"
type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"

let appKey = ["notification-settings", "app"]
let chatKey = ["notification-settings", "chat"]

let isChatPreferenceName = name => name === #chat || name === #chatRequest

let omit = (source, excluded) =>
  (
    isNative
      ? JsObject.omitBabelRest(source, excluded)
      : JsObject.omitOwnEnumerable(source, excluded)
  )->settingsFromFields

let appPreferencesWithoutChat = preferences => {
  JsObject.getOwnValue(preferences, JsObject.String("chat"))->ignore
  omit(preferences, ["chat"])
}

let chatPreferencesForSettings = preferences => {
  let chat = preferences.chat
  let chatRequest = preferences.chatRequest
  settingsFromChat({chat, chatRequest})
}

type split = {appUpdate: settings, chatUpdate: settings}

let splitUpdate = update => {
  let chat = chatUpdate(update)
  let chatRequest = chatRequestUpdate(update)
  JsObject.getOwnValue(update, JsObject.String("$type"))->ignore
  let appUpdate = omit(update, ["chat", "chatRequest", "$type"])
  let chatFields = dict{}
  switch chat {
  | Some(value) => chatFields->Dict.set("chat", JsValue.toUnknown(value))
  | None => ()
  }
  switch chatRequest {
  | Some(value) => chatFields->Dict.set("chatRequest", JsValue.toUnknown(value))
  | None => ()
  }
  {appUpdate, chatUpdate: settingsFromFields(chatFields)}
}

let hasUpdates = update => settingsKeys(update)->Array.length > 0

let mergeSettings = (old, update) =>
  if isNative {
    JsObject.assignTwo(dict{}, old, update)->settingsFromFields
  } else {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, old)
    JsObject.copyOwnEnumerableTo(copy, update)
    settingsFromFields(copy)
  }

let optimisticUpdate = (client, update) => {
  let {appUpdate, chatUpdate} = splitUpdate(update)
  if hasUpdates(appUpdate) {
    ReactQuery.updateQueryData(client, appKey, old =>
      JsValue.isTruthy(old) ? Nullable.make(mergeSettings(old, appUpdate)) : old
    )->ignore
  }
  if hasUpdates(chatUpdate) {
    ReactQuery.updateQueryData(client, chatKey, old =>
      JsValue.isTruthy(old) ? Nullable.make(mergeSettings(old, chatUpdate)) : old
    )->ignore
  }
}

let useNotificationSettingsQuery = input => {
  let enabled = enabled(input->Option.getOr(({}: queryOptions)))
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useOptionalEnabledQuery({
    queryKey: appKey,
    queryFn: async () => {
      let data = await RescriptAtproto.Client.callWithoutParams(client, getAppPreferences)
      appPreferencesWithoutChat(data.preferences)
    },
    optionalEnabled: enabled,
  })
}

let useChatNotificationSettingsQuery = input => {
  let enabled = enabled(input->Option.getOr(({}: queryOptions)))
  let client = ListQueryContext.useChatClient()
  ReactQuery.useOptionalEnabledQuery({
    queryKey: chatKey,
    queryFn: async () => {
      let data = await RescriptAtproto.Client.callWithoutParams(client, getChatPreferences)
      chatPreferencesForSettings(data.preferences)
    },
    optionalEnabled: enabled,
  })
}

let useNotificationSettingsUpdateMutation = () => {
  let appClient = ListQueryContext.useAppviewClient()
  let chatClient = ListQueryContext.useChatClient()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useSyncOptimisticErrorMutation({
    mutationFn: async update => {
      let {appUpdate, chatUpdate} = splitUpdate(update)
      let app = hasUpdates(appUpdate)
        ? Some(RescriptAtproto.Client.call(appClient, putAppPreferences, appUpdate))
        : None
      let chat = hasUpdates(chatUpdate)
        ? Some(RescriptAtproto.Client.call(chatClient, putChatPreferences, chatUpdate))
        : None
      let _ = await JsPromise.allOptional([app, chat])
    },
    onMutate: update => optimisticUpdate(queryClient, update),
    onError: error => {
      logError("Could not update notification settings", {message: error})
      ReactQuery.invalidateQueries(queryClient, {queryKey: appKey})->ignore
      ReactQuery.invalidateQueries(queryClient, {queryKey: chatKey})->ignore
      showToast(Lingui.t`Could not update notification settings`, {kind: #error})
    },
  })
}
