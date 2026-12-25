type props = {navigation: Bindings.ReactNavigation.navigation}

let \"FindContactsFlowScreen" = React.component(({navigation}: props) => {
  let {translate: l} = Bindings.Lingui.useLingui()
  let (state, dispatch) = ContactsFlowState.useFindContactsFlowState(None)
  let (transitionDirection, setTransitionDirection) = Bindings.ReactState.useVariantState(#Forward)
  let overrideGoBack = ContactsFlowState.step(state) === "2: verify number"
  Bindings.ReactNavigation.usePreventRemove(overrideGoBack, () => {
    setTransitionDirection(#Backward)
    dispatch(ContactsFlowState.Back({}))
    Bindings.Timer.setTimeoutDefault(() => setTransitionDirection(#Forward))->ignore
  })
  ContactDiscoveryUi.useEnableMinimalShellMode()
  <SettingsScreenUi.Screen>
    {ContactDiscoveryUi.isNative
      ? <Bindings.Reanimated.LayoutConfig skipEntering=true skipExiting=true>
          <OnboardingContactsUi.ScreenTransition
            key={ContactsFlowState.step(state)} direction=transitionDirection
          >
            <FindContactsFlow
              state
              dispatch
              context=#Standalone
              onCancel={() =>
                if navigation->Bindings.ReactNavigation.canGoBack {
                  navigation->Bindings.ReactNavigation.goBack
                } else {
                  navigation->Bindings.ReactNavigation.navigateWithPop(
                    "FindContactsFlow",
                    None,
                    {"pop": true},
                  )
                }}
            />
          </OnboardingContactsUi.ScreenTransition>
        </Bindings.Reanimated.LayoutConfig>
      : <ContactDiscoveryUi.ErrorScreen
          title={l(Bindings.Lingui.msgTag`Not available on this platform.`)}
          message={l(Bindings.Lingui.msgTag`Please use the native app to sync your contacts.`)}
          showHeader=true
        />}
  </SettingsScreenUi.Screen>
})
