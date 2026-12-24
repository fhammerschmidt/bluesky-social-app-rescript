type props = {navigation: Bindings.ReactNavigation.navigation}

let \"LegacyNotificationSettingsScreen" = React.component(({navigation}: props) => {
  Bindings.ReactNavigation.useFocusEffect(
    React.useCallback1(
      () => navigation->Bindings.ReactNavigation.replace("NotificationSettings"),
      [navigation],
    ),
  )
  React.null
})
