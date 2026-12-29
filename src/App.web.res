SentryUser.identifyDevice(Identifiers.getDeviceId(), Analytics.setupDeviceId)->ignore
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
    AppRootLifecycle.useResumeSession(resumeSession, setReady, "session: resumeSession failed")
    AppRootLifecycle.useSessionDroppedToast(translate)

    // The original React Compiler cached this account subtree, then the
    // splash and theme wrappers independently. Keep those stable boundaries
    // when compiling lowered JSX; account changes still remount the keyed tree.
    let toastOutlet = React.useMemo0(() => <AppRootLifecycle.ToastOutlet />)
    let accountContent = React.useMemo2(() =>
      <VideoVolumeContext>
        <ActiveVideoWebContext>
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
                                            <NativeSafeArea.Provider>
                                              <ProgressGuide>
                                                <ServiceConfigProvider>
                                                  <EmailVerification>
                                                    <UseHideBottomBarBorder>
                                                      <IntentDialogs>
                                                        <Translation>
                                                          <Hotkeys>
                                                            <AppShell />
                                                          </Hotkeys>
                                                        </Translation>
                                                      </IntentDialogs>
                                                    </UseHideBottomBarBorder>
                                                  </EmailVerification>
                                                </ServiceConfigProvider>
                                              </ProgressGuide>
                                            </NativeSafeArea.Provider>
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
        </ActiveVideoWebContext>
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
  SessionActivity.useSessionActivity()
  let isReady = AppRootLifecycle.useRootReady()
  if !isReady {
    React.null
  } else {
    // These providers cannot depend on data or session state from InnerApp.
    <GeolocationProvider>
      <AppConfig>
        <A11y>
          <NativeKeyboardController.Provider>
            <ShellOnboarding>
              <Analytics.ProviderView>
                <SessionProvider>
                  <PreferenceProviders>
                    <I18nProvider>
                      <ShellState>
                        <Dialogs>
                          <LightboxState>
                            <Portal.ProviderView>
                              <Landing>
                                <InnerApp />
                              </Landing>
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
