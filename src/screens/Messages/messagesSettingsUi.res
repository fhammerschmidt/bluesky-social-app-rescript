type route = {key: string, name: [#MessagesSettings], params?: unit}
type screenProps = {route: route, navigation: ReactNavigation.navigation}
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
external screenFromFields: dict<unknown> => screenProps = "%identity"

let copyScreenProps = props =>
  if isNative {
    JsObject.copy(props)
  } else {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, props)
    screenFromFields(copy)
  }

type ageCopy = {chatsInfoText: string}

@module("#/components/ageAssurance/useAgeAssuranceCopy")
external useAgeAssuranceCopy: unit => ageCopy = "useAgeAssuranceCopy"

module AgeRestrictedScreen = {
  type props = {screenTitle: string, infoText: string, children: React.element}

  @module("#/components/ageAssurance/AgeRestrictedScreen")
  external make: React.component<props> = "AgeRestrictedScreen"
}

@get external did: Nullable.t<ListQueryContext.account> => option<string> = "did"

type backgroundPreferences = {playSoundChat: bool}

type backgroundContext = {
  preferences: backgroundPreferences,
  setPref: ([#playSoundChat], bool) => unit,
}

// The provider belongs to this app's local Expo notification-handler module.
@module("@bsky.app/expo-background-notification-handler/src/BackgroundNotificationHandlerProvider")
external useBackgroundNotificationPreferences: unit => backgroundContext =
  "useBackgroundNotificationPreferences"

@module("#/lib/notifications/channels") external chatChannelId: string = "CHAT_CHANNEL_ID"

@module("#/lib/notifications/channels")
external openNotificationChannelSettings: string => promise<unit> =
  "openNotificationChannelSettings"

type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"

let showError = translate =>
  showToast(translate(Lingui.msgTag`Failed to update settings`), {kind: #error})
