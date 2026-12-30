let stack = NavigationStack.createNativeStackNavigator()

module Stack = {
  let make = NavigationStack.navigator(stack)
}

module Screen = {
  let make: React.component<
    NavigationStack.Registry.screenProps<unit>,
  > = NavigationStack.Registry.screen(stack)
}

module PushHandlers = {
  @react.component
  let make = () => {
    Notifications.useNotificationsRegistration()
    UseNotificationHandler.useNotificationsHandler()
    React.null
  }
}

module Home = {
  @react.component
  let make = () => <>
    {if AppEnv.isNative {
      <PushHandlers />
    } else {
      ReactElements.falseNode
    }}
    <Takendown />
  </>
}

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let theme = RescriptUi.useTheme()
  let {showLoggedOut} = LoggedOutState.useLoggedOutView()
  let {setShowLoggedOut} = LoggedOutState.useLoggedOutViewControls()
  <Navigation restricted=true>
    {if showLoggedOut {
      <LoggedOut onDismiss={() => setShowLoggedOut(false)} />
    } else {
      <Stack screenOptions={{headerShown: false, contentStyle: NativeStyle.Object(theme.atoms.bg)}}>
        <Screen name="Takendown" component={NavigationStack.Registry.component(Home.make)} />
        <Screen name="ModerationInbox" component=NavigationRegistry.moderationInboxScreen />
        <Screen
          name="ModerationInboxNoticeDetails"
          component=NavigationRegistry.moderationInboxNoticeDetailsScreen
        />
        <Screen
          name="ModerationInboxReportDetails"
          component=NavigationRegistry.moderationInboxReportDetailsScreen
        />
        <Screen
          name="ModerationInboxSettings" component=NavigationRegistry.moderationInboxSettingsScreen
        />
      </Stack>
    }}
    <InAppBrowserConsent />
    <Portal.OutletView />
    <AgeAssuranceScreenUi.BottomSheetOutlet />
  </Navigation>
}

let \"TakendownNavigator" = make
