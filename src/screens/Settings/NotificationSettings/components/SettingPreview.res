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
          switch (list, NotificationPreferencesUi.push(preference)) {
          | (true, true) => l(Lingui.msgTag`In-app, push, everyone`)
          | (true, false) => l(Lingui.msgTag`In-app, everyone`)
          | (false, true) => l(Lingui.msgTag`Push, everyone`)
          | (false, false) => l(Lingui.msgTag`Off`)
          }
        } else if NotificationPreferencesUi.includeValue(preference) === Some("follows") {
          switch (list, NotificationPreferencesUi.push(preference)) {
          | (true, true) => l(Lingui.msgTag`In-app, push, people you follow`)
          | (true, false) => l(Lingui.msgTag`In-app, people you follow`)
          | (false, true) => l(Lingui.msgTag`Push, people you follow`)
          | (false, false) => l(Lingui.msgTag`Off`)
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
