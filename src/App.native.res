SentryUser.identifyDevice(Identifiers.getDeviceId(), Analytics.setupDeviceId)->ignore
ExpoSplashScreen.preventAutoHideAsync()->ignore

if AppEnv.isIos {
  NativeSystemUi.setBackgroundColorAsync("black")->ignore
}

if AppEnv.isAndroid {
  NativeSystemUi.Orientation.unlockValue()
  ->JsPromise.catchRaw(reason =>
    Logger.logger.debug(
      "Could not unlock orientation",
      Some(dict{"safeMessage": JsValue.toUnknown(reason)}),
    )
  )
  ->ignore
}

// Begin geolocation and shared configuration as early as the original root.
GeolocationProvider.resolve()->ignore
Index.prefetchAgeAssuranceConfig()
LiveEventContext.prefetchLiveEvents()->ignore
AppConfig.prefetchAppConfig()->ignore

module AgeAssuranceProvider = Index

module InnerApp = {
  @react.component
  let make = () => {
    let (isReady, setReady) = ReactState.useBoolState(false)
    let {currentAccount} = SessionContexts.useSession()
    let {resumeSession} = SessionContexts.useSessionApi()
    let theme = UseColorModeTheme.useColorModeTheme()
    let {translate} = Lingui.useLingui()
    let hasCheckedLanding = UseLandingEntry.useLandingEntry()
    let did = currentAccount->Option.map(account => account.did)
    AppRootLifecycle.useResumeSession(resumeSession, setReady, "session: resume failed")
    AppRootLifecycle.useSessionDroppedToast(translate)

    // The original React Compiler cached this account subtree, then the
    // splash and theme wrappers independently. Keep those stable boundaries
    // when compiling lowered JSX; account changes still remount the keyed tree.
    let toastOutlet = React.useMemo0(() => <AppRootLifecycle.ToastOutlet />)
    let accountContent = React.useMemo2(() =>
      <VideoVolumeContext>
        <GestureHandler.RootView style=RescriptUi.hFull>
          <React.Fragment key=?did>
            <Analytics.FeaturesView>
              <ReactQueryProvider currentDid=did>
                <BetaUserStorageSync />
                <PolicyUpdateContext>
                  <LiveEventContext>
                    <AgeAssuranceProvider>
                      <ShellComposerState>
                        <MessageProviders>
                          <LabelDefinitions>
                            <ModerationOptions>
                              <LoggedOutState>
                                <SelectedFeed>
                                  <ThreadgateHiddenReplies>
                                    <HomeBadge>
                                      <Unread>
                                        <ExpoBackgroundNotificationHandler.Provider>
                                          <ThreadMutes>
                                            <ProgressGuide>
                                              <ServiceConfigProvider>
                                                <Sync />
                                                <EmailVerification>
                                                  <UseHideBottomBarBorder>
                                                    <GlobalGestureEvents>
                                                      <IntentDialogs>
                                                        <Translation>
                                                          <TestCtrls />
                                                          <AppShell />
                                                        </Translation>
                                                      </IntentDialogs>
                                                    </GlobalGestureEvents>
                                                  </UseHideBottomBarBorder>
                                                </EmailVerification>
                                              </ServiceConfigProvider>
                                            </ProgressGuide>
                                          </ThreadMutes>
                                        </ExpoBackgroundNotificationHandler.Provider>
                                      </Unread>
                                    </HomeBadge>
                                  </ThreadgateHiddenReplies>
                                </SelectedFeed>
                              </LoggedOutState>
                            </ModerationOptions>
                          </LabelDefinitions>
                        </MessageProviders>
                      </ShellComposerState>
                    </AgeAssuranceProvider>
                  </LiveEventContext>
                </PolicyUpdateContext>
              </ReactQueryProvider>
            </Analytics.FeaturesView>
          </React.Fragment>
          {toastOutlet}
        </GestureHandler.RootView>
      </VideoVolumeContext>
    , (did, toastOutlet))
    let ready = isReady && hasCheckedLanding
    let splashContent = React.useMemo2(() =>
      <ContextMenuProvider>
        <Splash isReady=ready>{accountContent}</Splash>
      </ContextMenuProvider>
    , (ready, accountContent))
    React.useMemo2(() =>
      <RescriptUi.ThemeProvider theme>
        <ThemeContext theme>{splashContent}</ThemeContext>
      </RescriptUi.ThemeProvider>
    , (theme, splashContent))
  }
}

@react.component
let make = () => {
  let isReady = AppRootLifecycle.useRootReady()
  if !isReady {
    React.null
  } else {
    // These providers cannot depend on data or session state from InnerApp.
    <GeolocationProvider>
      <AppConfig>
        <A11y>
          <NativeKeyboardController.Provider preload=false>
            <ShellOnboarding>
              <Analytics.ProviderView>
                <SessionProvider>
                  <PreferenceProviders>
                    <I18nProvider>
                      <ShellState>
                        <Dialogs>
                          <LightboxState>
                            <Portal.ProviderView>
                              <BottomSheetProvider>
                                <Landing>
                                  <NativeSafeArea.Provider
                                    initialMetrics=NativeSafeArea.initialWindowMetrics
                                  >
                                    <InnerApp />
                                  </NativeSafeArea.Provider>
                                </Landing>
                              </BottomSheetProvider>
                            </Portal.ProviderView>
                          </LightboxState>
                        </Dialogs>
                      </ShellState>
                    </I18nProvider>
                  </PreferenceProviders>
                </SessionProvider>
              </Analytics.ProviderView>
            </ShellOnboarding>
          </NativeKeyboardController.Provider>
        </A11y>
      </AppConfig>
    </GeolocationProvider>
  }
}

let default = SentryRuntime.\"Sentry".wrap(make)
