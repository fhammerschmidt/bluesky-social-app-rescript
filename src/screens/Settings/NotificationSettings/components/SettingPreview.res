module Lingui = Bindings.Lingui

type props = {preference?: NotificationPreferencesUi.preference}

let \"SettingPreview" = React.component(({?preference}: props) => {
  let {translate: l} = Lingui.useLingui()
  switch preference {
  | Some(preference) if Bindings.JsValue.isTruthy(preference) =>
    React.string(
      if Bindings.JsObject.hasProperty(preference, "include") {
        let list =
          Bindings.JsObject.hasProperty(preference, "list") &&
          NotificationPreferencesUi.list(preference)
        if NotificationPreferencesUi.includeValue(preference) === Some("all") {
          if list && NotificationPreferencesUi.push(preference) {
            l(Lingui.msgTag`In-app, push, everyone`)
          } else if list {
            l(Lingui.msgTag`In-app, everyone`)
          } else if NotificationPreferencesUi.push(preference) {
            l(Lingui.msgTag`Push, everyone`)
          } else {
            l(Lingui.msgTag`Off`)
          }
        } else if NotificationPreferencesUi.includeValue(preference) === Some("follows") {
          if list && NotificationPreferencesUi.push(preference) {
            l(Lingui.msgTag`In-app, push, people you follow`)
          } else if list {
            l(Lingui.msgTag`In-app, people you follow`)
          } else if NotificationPreferencesUi.push(preference) {
            l(Lingui.msgTag`Push, people you follow`)
          } else {
            l(Lingui.msgTag`Off`)
          }
        } else {
          l(Lingui.msgTag`Off`)
        }
      } else if (
        NotificationPreferencesUi.list(preference) && NotificationPreferencesUi.push(preference)
      ) {
        l(Lingui.msgTag`In-app, push`)
      } else if NotificationPreferencesUi.list(preference) {
        l(Lingui.msgTag`In-app`)
      } else if NotificationPreferencesUi.push(preference) {
        l(Lingui.msgTag`Push`)
      } else {
        l(Lingui.msgTag`Off`)
      },
    )
  | _ => React.null
  }
})

let make = \"SettingPreview"
