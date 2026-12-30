// The native preferences module has no browser equivalent.
let backgroundNotificationHandler: NotificationHandlerTypes.handler = {
  getAllPrefsAsync: async () => Nullable.fromOption(Some(dict{})),
  getBoolAsync: async _ => false,
  getStringAsync: async _ => Null.fromOption(Some("")),
  getStringArrayAsync: async _ => Null.fromOption(Some([])),
  setBoolAsync: async (_, _) => (),
  setStringAsync: async (_, _) => (),
  setStringArrayAsync: async (_, _) => (),
  addToStringArrayAsync: async (_, _) => (),
  removeFromStringArrayAsync: async (_, _) => (),
  addManyToStringArrayAsync: async (_, _) => (),
  removeManyFromStringArrayAsync: async (_, _) => (),
  setBadgeCountAsync: async _ => (),
}

let \"BackgroundNotificationHandler" = backgroundNotificationHandler
