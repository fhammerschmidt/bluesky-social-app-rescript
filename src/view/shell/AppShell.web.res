module Ui = RescriptUi
module Style = NativeStyle

let styles = NativeApi.StyleSheet.create({
  "drawerMask": Style.Object(
    dict{
      "position": JsValue.toUnknown("fixed"),
      "width": JsValue.toUnknown("100%"),
      "height": JsValue.toUnknown("100%"),
      "top": JsValue.toUnknown(0.),
      "left": JsValue.toUnknown(0.),
    },
  ),
  "drawerContainer": Style.Object(
    dict{
      "display": JsValue.toUnknown("flex"),
      "position": JsValue.toUnknown("fixed"),
      "top": JsValue.toUnknown(0.),
      "left": JsValue.toUnknown(0.),
      "height": JsValue.toUnknown("100%"),
      "width": JsValue.toUnknown(330.),
      "maxWidth": JsValue.toUnknown("80%"),
    },
  ),
})

module DrawerLayoutView = {
  @react.component
  let make = (~children) => {
    let theme = Ui.useTheme()
    let isDrawerOpen = DrawerOpen.useIsDrawerOpen()
    let setDrawerOpen = DrawerOpen.useSetDrawerOpen()
    let {gtTablet} = Breakpoints.useBreakpoints()
    let {translate} = Lingui.useLingui()
    let showDrawer = !gtTablet && isDrawerOpen
    let (showDrawerDelayedExit, setShowDrawerDelayedExit) = ReactState.useBoolState(showDrawer)
    React.useLayoutEffect2(() =>
      if showDrawer !== showDrawerDelayedExit {
        if showDrawer {
          setShowDrawerDelayedExit(true)
          None
        } else {
          let timeout = Timer.setTimeout(() => setShowDrawerDelayedExit(false), 160.)
          Some(() => Timer.clearTimeout(timeout))
        }
      } else {
        None
      }
    , (showDrawer, showDrawerDelayedExit))
    <>
      {children}
      {showDrawerDelayedExit
        ? <>
            <RadixFocus.RemoveScrollBar />
            <NativeControls.OutsideTouchable
              onPress={event =>
                if NativeEvents.directTarget(event) {
                  setDrawerOpen(false)
                }}
              accessibilityLabel={translate(Lingui.msgTag`Close drawer menu`)}
              accessibilityHint=""
            >
              <NativeView
                style={Style.Array([
                  styles["drawerMask"],
                  Style.Object(
                    dict{
                      "backgroundColor": JsValue.toUnknown(
                        showDrawer ? AppShellUi.overlayColor(theme, ~android=false) : "transparent",
                      ),
                    },
                  ),
                  Ui.transitionColor,
                ])}
              >
                <NativeView
                  style={Style.Array([
                    styles["drawerContainer"],
                    showDrawer ? Ui.slideInLeft : Ui.slideOutLeft,
                  ])}
                >
                  <Drawer />
                </NativeView>
              </NativeView>
            </NativeControls.OutsideTouchable>
          </>
        : ReactElements.falseNode}
    </>
  }
}

module Inner = {
  @react.component
  let make = () => {
    let navigator = ReactNavigation.useNavigation()
    let closeAll = SettingsRootUi.useCloseAllActiveElements()
    let {state: policy} = PolicyUpdateContext.usePolicyUpdateContext()
    let welcome = AppShellUi.useWelcomeModal()
    UseIntentHandler.useIntentHandler()
    React.useEffect2(
      () => Some(ReactNavigation.addStateListenerCallback(navigator, closeAll)),
      (navigator, closeAll),
    )
    let drawerLayout = React.useCallback0(({children}: NavigationStack.layoutProps) =>
      <DrawerLayoutView>{children}</DrawerLayoutView>
    )
    <>
      <AppShellUi.ErrorBoundary>
        <NavigationTree.FlatNavigatorView layout=drawerLayout />
      </AppShellUi.ErrorBoundary>
      <ShellComposer />
      <MutedWordsDialog />
      <AppShellUi.Signin />
      <AppShellUi.Email />
      <AgeAssuranceRedirectDialog />
      <LinkWarning />
      <Lightbox />
      <AppShellUi.Nux />
      <ReportDialog.GlobalView />
      <AtmosphereFirstActionWelcomeDialog.Global />
      {welcome.isOpen ? <AppShellUi.WelcomeModal control=welcome /> : ReactElements.falseNode}
      {policy.completed ? <Portal.OutletView /> : ReactElements.falseNode}
      <PolicyUpdatePortal.OutletView />
    </>
  }
}

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let {state} = AgeAssuranceUi.useAgeAssurance()
  let {currentAccount} = SessionContexts.useSession()
  <NativeView style={Style.Array([Ui.utilScreenOuter, Style.Object(theme.atoms.bg)])}>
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
