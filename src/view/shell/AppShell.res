module Ui = RescriptUi
module Style = NativeStyle

module DrawerLayoutView = {
  @react.component
  let make = (~children) => {
    let theme = Ui.useTheme()
    let isDrawerOpen = DrawerOpen.useIsDrawerOpen()
    let setDrawerOpen = DrawerOpen.useSetDrawerOpen()
    let swipeDisabled = DrawerSwipeDisabled.useIsDrawerSwipeDisabled()
    let {width} = NativeDimensions.useWindowDimensions()
    let {gtMobile: hasTabletSidebar} = Breakpoints.useBreakpoints()
    let canGoBack = ReactNavigation.useNavigationState(state =>
      !NavigationRoutes.isStateAtTabRoot(state)
    )
    let {hasSession} = SessionContexts.useSession()
    let swipeEnabled = !hasTabletSidebar && !canGoBack && hasSession && !swipeDisabled
    React.useEffect3(() => {
      if hasTabletSidebar && isDrawerOpen {
        setDrawerOpen(false)
      }
      None
    }, (hasTabletSidebar, isDrawerOpen, setDrawerOpen))
    let renderDrawerContent = React.useCallback0(() => <Drawer />)
    let onOpen = React.useCallback1(() => setDrawerOpen(true), [setDrawerOpen])
    let onClose = React.useCallback1(() => setDrawerOpen(false), [setDrawerOpen])
    <DrawerLayout.DrawerView
      renderDrawerContent
      drawerStyle={Style.Object(dict{"width": JsValue.toUnknown(Math.min(400., width * 0.8))})}
      configureGestureHandler={handler =>
        if swipeEnabled {
          if isDrawerOpen {
            DrawerLayout.withGestureOffsets(handler, {"activeOffsetX": [-1., 1.]})
          } else {
            // Android needs enough travel for a native scroll gesture's block relation to activate.
            DrawerLayout.withGestureOffsets(
              handler,
              {"failOffsetX": -1., "activeOffsetX": AppEnv.isAndroid ? 20. : 5.},
            )
          }
        } else {
          DrawerLayout.withGestureOffsets(
            handler,
            {"onBegin": None, "failOffsetX": [0., 0.], "failOffsetY": [0., 0.]},
          )
        }}
      open_={isDrawerOpen && !hasTabletSidebar}
      onOpen
      onClose
      swipeEdgeWidth=width
      swipeMinVelocity=100.
      swipeMinDistance=10.
      drawerType={AppEnv.isIos ? #slide : #front}
      overlayStyle={Style.Object(
        dict{
          "backgroundColor": JsValue.toUnknown(
            AppShellUi.overlayColor(theme, ~android=AppEnv.isAndroid),
          ),
        },
      )}
    >
      {children}
    </DrawerLayout.DrawerView>
  }
}

module Inner = {
  @react.component
  let make = () => {
    let insets = NativeSafeArea.useInsets()
    let {state: policy} = PolicyUpdateContext.usePolicyUpdateContext()
    let closeAny = AppShellUi.useCloseAnyActiveElement()
    Notifications.useNotificationsRegistration()
    UseNotificationHandler.useNotificationsHandler()
    Channels.useNotificationChannels()
    React.useEffect1(() =>
      if AppEnv.isAndroid {
        let listener = NativeApi.BackHandler.addHardwareBackListener(closeAny)
        Some(() => NativeApi.BackHandler.remove(listener))
      } else {
        None
      }
    , [closeAny])
    let navigation = ReactNavigation.useNavigation()
    let dedupe = UseDedupe.useDedupe(Some(1000.))
    React.useEffect2(() =>
      if AppEnv.isAndroid {
        // Re-register the active native video view after Android navigation changes.
        let onFocusOrBlur = () =>
          Timer.setTimeout(() => dedupe(BlueskyVideo.updateActiveViewAsync)->ignore, 500.)->ignore
        ReactNavigation.addStateListenerCallback(navigation, onFocusOrBlur)->ignore
        Some(() => ReactNavigation.removeStateListenerCallback(navigation, onFocusOrBlur))
      } else {
        None
      }
    , (dedupe, navigation))
    let drawerLayout = React.useCallback0(({children}: NavigationStack.layoutProps) =>
      <DrawerLayoutView>{children}</DrawerLayoutView>
    )
    <>
      <NativeView style={Style.Array([Ui.hFull])}>
        <AppShellUi.ErrorBoundary
          style={Style.Object(
            dict{
              "paddingTop": JsValue.toUnknown(insets.top),
              "paddingBottom": JsValue.toUnknown(insets.bottom),
            },
          )}
        >
          <NavigationTree.TabsNavigatorView layout=drawerLayout />
        </AppShellUi.ErrorBoundary>
      </NativeView>
      <ShellComposer />
      <MutedWordsDialog />
      <AppShellUi.Signin />
      <AppShellUi.Email />
      <AgeAssuranceRedirectDialog />
      <InAppBrowserConsent />
      <LinkWarning />
      <Lightbox />
      <AppShellUi.Nux />
      <ReportDialog.GlobalView />
      <AtmosphereFirstActionWelcomeDialog.Global />
      {policy.completed
        ? <>
            <Portal.OutletView />
            <AgeAssuranceScreenUi.BottomSheetOutlet />
          </>
        : ReactElements.falseNode}
      <PolicyUpdatePortal.OutletView />
    </>
  }
}

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let {state} = AgeAssuranceUi.useAgeAssurance()
  let {currentAccount} = SessionContexts.useSession()
  let fullyExpandedCount = DialogStateContext.useDialogFullyExpandedCountContext()
  let {gtMobile} = Breakpoints.useBreakpoints()
  UseIntentHandler.useIntentHandler()
  UseOTAUpdates.useOTAUpdateRecovery()
  React.useEffect1(() => {
    AppShellUi.setSystemUITheme(#theme, theme)
    None
  }, [theme])
  let dark = ShellComposerUi.themeName(theme) !== #light
  <NativeView
    testID="mobileShellView" style={Style.Array([Ui.hFull, Style.Object(theme.atoms.bg)])}
  >
    <NativeSystemUi.StatusBar
      animated=true
      hidden=false
      verticalBarBehaviorIOS={gtMobile ? #automatic : #disabled}
      style={dark || (AppEnv.isIos && !Ui.isLiquidGlass && fullyExpandedCount > 0) ? #light : #dark}
    />
    <NativeSystemUi.NavigationBar hidden=false style={dark ? #light : #dark} />
    {switch AppShellUi.accountStatus(currentAccount) {
    | Some("takendown") => <AppShellUi.TakenDown />
    | Some("deactivated") => <AppShellUi.Deactivated />
    | _ =>
      <>
        {switch AppShellUi.phase(state) {
        | Unavailable => <DataUnavailableScreen />
        | NoAccess => <NoAccessScreen />
        | Ready =>
          <Navigation>
            <Inner />
          </Navigation>
        }}
        <RedirectOverlay />
      </>
    }}
    <AppShellUi.PassiveAnalytics />
  </NativeView>
}

let \"Shell" = make
