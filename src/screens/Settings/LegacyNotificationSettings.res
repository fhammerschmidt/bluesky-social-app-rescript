type props = {navigation: ReactNavigation.navigation}

let \"LegacyNotificationSettingsScreen" = React.component(({navigation}: props) => {
  ReactNavigation.useFocusEffect(
    React.useCallback1(
      () => navigation->ReactNavigation.replace("NotificationSettings"),
      [navigation],
    ),
  )
  React.null
})
