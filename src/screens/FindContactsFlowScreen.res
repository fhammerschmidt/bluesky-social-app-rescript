type props = {navigation: ReactNavigation.navigation}

let \"FindContactsFlowScreen" = React.component(({navigation}: props) => {
  let {translate: l} = Lingui.useLingui()
  let (state, dispatch) = ContactsFlowState.useFindContactsFlowState(None)
  let (transitionDirection, setTransitionDirection) = ReactState.useVariantState(#Forward)
  let overrideGoBack = ContactsFlowState.step(state) === "2: verify number"
  ReactNavigation.usePreventRemove(overrideGoBack, () => {
    setTransitionDirection(#Backward)
    dispatch(ContactsFlowState.Back({}))
    Timer.setTimeoutDefault(() => setTransitionDirection(#Forward))->ignore
  })
  ContactDiscoveryUi.useEnableMinimalShellMode()
  <SettingsScreenUi.Screen>
    {ContactDiscoveryUi.isNative
      ? <Reanimated.LayoutConfig skipEntering=true skipExiting=true>
          <OnboardingContactsUi.ScreenTransition
            key={ContactsFlowState.step(state)} direction=transitionDirection
          >
            <FindContactsFlow
              state
              dispatch
              context=#Standalone
              onCancel={() =>
                if navigation->ReactNavigation.canGoBack {
                  navigation->ReactNavigation.goBack
                } else {
                  navigation->ReactNavigation.navigateWithPop(
                    "FindContactsFlow",
                    None,
                    {"pop": true},
                  )
                }}
            />
          </OnboardingContactsUi.ScreenTransition>
        </Reanimated.LayoutConfig>
      : <ContactDiscoveryUi.ErrorScreen
          title={l(Lingui.msgTag`Not available on this platform.`)}
          message={l(Lingui.msgTag`Please use the native app to sync your contacts.`)}
          showHeader=true
        />}
  </SettingsScreenUi.Screen>
})
