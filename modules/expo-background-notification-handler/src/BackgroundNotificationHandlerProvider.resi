type key = [#playSoundChat]
type setter = (key, bool) => promise<unit>

type context = {
  preferences?: Null.t<NotificationHandlerTypes.preferences>,
  setPref?: setter,
}

type props = {children: React.element}
let useBackgroundNotificationPreferences: unit => context
let make: React.component<props>
let \"BackgroundNotificationPreferencesProvider": React.component<props>
