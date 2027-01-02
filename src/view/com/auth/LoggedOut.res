module Style = NativeStyle
type props = {onDismiss?: unit => unit}

let \"LoggedOutScreenState" = LoggedOutScreenState.legacyEnum

let initialState = requested =>
  switch requested {
  | Some("new") => LoggedOutScreenState.CreateAccount
  | Some("starterpack") => StarterPack
  | Some("groupchat") => GroupChatJoinRequest
  | None => Splash
  | Some(_) => Login
  }

@react.componentWithProps
let make = ({?onDismiss}: props) => {
  let {translate: l} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let theme = RescriptUi.useTheme()
  let insets = NativeSafeArea.useInsets()
  ContactDiscoveryUi.useEnableMinimalShellMode()
  let {requestedAccountSwitchTo} = LoggedOutState.useLoggedOutView()
  let initialScreenState = initialState(requestedAccountSwitchTo)
  let (screenState, setScreenState) = LoggedOutScreenState.useState(initialScreenState)
  let {clearRequestedAccount} = LoggedOutState.useLoggedOutViewControls()
  let setActiveLanding = Landing.useSetActiveLanding()

  let queryClient = ReactQuery.useQueryClient()
  let {accounts} = SessionAccount.useSession()
  let client = ListQueryContext.useAppviewClient()
  React.useEffect3(() => {
    let actors = accounts->Array.map(account => account.did)
    if Array.length(actors) > 0 {
      ReactQuery.prefetchQuery(
        queryClient,
        {
          queryKey: ProfileQueryCache.profilesQueryKey(actors),
          staleTime: QueryTiming.fiveMinutes,
          queryFn: async () =>
            await RescriptAtproto.Client.call(client, ProfileQueries.getProfiles, {actors: actors}),
        },
      )->ignore
    }
    None
  }, (accounts, client, queryClient))

  let onPressDismiss = React.useCallback3(() => {
    onDismiss->Option.forEach(callback => callback())
    clearRequestedAccount()
    // Dismissing a modal also clears the original landing context.
    ReactState.dispatchValue(setActiveLanding)(None)
  }, (clearRequestedAccount, onDismiss, setActiveLanding))

  // Back returns to the screen that opened this flow. Direct entry into login
  // or signup instead dismisses the modal (or falls back to native splash).
  let onPressBack = React.useCallback3(() =>
    switch initialScreenState {
    | Login | CreateAccount =>
      switch onDismiss {
      | Some(_) => onPressDismiss()
      | None => setScreenState(LoggedOutScreenState.Splash)
      }
    | _ => setScreenState(initialScreenState)
    }
  , (initialScreenState, onDismiss, onPressDismiss))

  <NativeView
    testID="noSessionView"
    style={Style.Array([
      RescriptUi.utilScreenOuter,
      Style.Object(theme.atoms.bg),
      Style.Object(
        dict{
          "paddingTop": JsValue.toUnknown(insets.top),
          "paddingBottom": JsValue.toUnknown(insets.bottom),
        },
      ),
    ])}
  >
    <LoggedOutUi.ErrorBoundary>
      {switch (onDismiss, screenState) {
      | (Some(_), Splash) =>
        <LoggedOutUi.DismissButton
          label={l(Lingui.msgTag`Go back`)}
          variant=#solid
          color=#secondary_inverted
          size=#small
          shape=#round
          pressableComponent=?{LoggedOutUi.nativePressable(LoggedOutUi.pressableScale)}
          style={Style.Array([
            RescriptUi.absolute,
            Style.Object(
              dict{
                "top": JsValue.toUnknown(insets.top + RescriptUi.spaceXl),
                "right": JsValue.toUnknown(insets.right + RescriptUi.spaceXl),
                "zIndex": JsValue.toUnknown(100.),
              },
            ),
          ])}
          onPress=onPressDismiss
        >
          <LoginFormUi.ButtonIcon icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" />
        </LoggedOutUi.DismissButton>
      | _ => React.null
      }}
      {switch screenState {
      | StarterPack => <StarterPackLandingScreen setScreenState />
      | GroupChatJoinRequest => <JoinRequest setScreenState />
      | Splash =>
        <SplashScreen
          onPressSignin={() => {
            setScreenState(LoggedOutScreenState.Login)
            PostUi.metricEvent(analytics, MetricEvent.splashSignInPressed, {})
          }}
          onPressCreateAccount={() => {
            setScreenState(LoggedOutScreenState.CreateAccount)
            PostUi.metricEvent(analytics, MetricEvent.splashCreateAccountPressed, {})
          }}
        />
      | Login =>
        <Login
          onPressBack
          onPressCreateAccount={() => setScreenState(LoggedOutScreenState.CreateAccount)}
        />
      | CreateAccount => <SignupScreen onPressBack />
      }}
    </LoggedOutUi.ErrorBoundary>
  </NativeView>
}

let \"LoggedOut" = make
