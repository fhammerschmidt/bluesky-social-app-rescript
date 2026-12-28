let navigationRef = ReactNavigation.createContainerRef()
let didHandlePushNotificationEntry = ref(false)

let getCurrentRouteName = () =>
  ReactNavigation.isReady(navigationRef)
    ? ReactNavigation.getCurrentRoute(navigationRef)->Option.map(ReactNavigation.routeName)
    : None

let isNavigationReady = () => ReactNavigation.isReady(navigationRef)

type destination<'params> = {name: string, params: 'params}
type messagesParams = {pushToConversation: string}

@module("#/lib/routes/navigation")
external getCommonNavigationAction: (
  destination<'params>,
  option<ReactNavigation.state>,
) => ReactNavigation.action = "getCommonNavigationAction"

@module("#/lib/routes/navigation")
external getMessagesNavigationAction: option<messagesParams> => ReactNavigation.action =
  "getMessagesNavigationAction"

type primaryTab = [#Home | #Search | #Messages | #Notifications]

@module("#/lib/routes/navigation")
external getTabNavigationAction: primaryTab => ReactNavigation.action = "getTabNavigationAction"

@module("#/lib/routes/navigation")
external getTabResetAction: primaryTab => ReactNavigation.action = "getTabResetAction"

let waitForState = resolve => {
  // The callback removes itself after the next navigation state event.
  let rec handler = () => {
    resolve()
    ReactNavigation.removeContainerStateListener(navigationRef, handler)
  }
  ReactNavigation.addContainerStateListener(navigationRef, handler)->ignore
}

let dispatchNavigationAction = action =>
  if isNavigationReady() {
    JsPromise.race([
      Promise.make((resolve, _) => {
        waitForState(resolve)
        ReactNavigation.dispatchContainer(navigationRef, action)
      }),
      Timeout.timeout(1000.),
    ])
  } else {
    Promise.resolve()
  }

// These helpers may also be used from outside RoutesContainer.
let navigate = destination => {
  let state = isNavigationReady() ? ReactNavigation.getRootState(navigationRef) : None
  let names = state->Option.flatMap(ReactNavigation.routeNames)
  if names->Option.mapOr(false, names => names->Array.includes(destination.name)) {
    dispatchNavigationAction(ReactNavigation.commonNavigate(destination.name, destination.params))
  } else {
    dispatchNavigationAction(getCommonNavigationAction(destination, state))
  }
}

// Reuse the container's linking rules for notification URLs.
let navigateToPath = path =>
  switch Linking.getNavigationActionFromPath(path) {
  | Some(action) => dispatchNavigationAction(action)
  | None => Promise.resolve()
  }

let resetToTab = tab => {
  if isNavigationReady() {
    dispatchNavigationAction(getTabNavigationAction(tab))->ignore
    if ReactNavigation.containerCanGoBack(navigationRef) {
      ReactNavigation.dispatchContainer(navigationRef, ReactNavigation.stackPopToTop())
    }
  }
}

// Resolves after the reset's navigation state event, or after the watchdog.
let reset = () =>
  if isNavigationReady() {
    ReactNavigation.dispatchContainer(navigationRef, getTabResetAction(#Home))
    JsPromise.race([Timeout.timeout(1000.), Promise.make((resolve, _) => waitForState(resolve))])
  } else {
    Promise.resolve()
  }

// These app-owned boundaries still share the original TS notification parser.
type notificationPayload
@get external reason: notificationPayload => string = "reason"
@get external recipientDid: notificationPayload => string = "recipientDid"
@get external convoId: notificationPayload => string = "convoId"

@module("#/lib/hooks/useNotificationHandler") @return(nullable)
external getNotificationPayload: ExpoNotifications.notification => option<notificationPayload> =
  "getNotificationPayload"

@module("#/lib/hooks/useNotificationHandler")
external isChatNotificationPayload: notificationPayload => bool = "isChatNotificationPayload"

@module("#/lib/hooks/useNotificationHandler")
external isModerationNotificationPayload: notificationPayload => bool =
  "isModerationNotificationPayload"

@module("#/lib/hooks/useNotificationHandler")
external storePayloadForAccountSwitch: notificationPayload => unit = "storePayloadForAccountSwitch"

@module("#/lib/hooks/useNotificationHandler")
external takeStoredModerationPush: option<string> => option<ModerationPush.payload> =
  "takeStoredModerationPush"

@module("#/lib/hooks/useNotificationHandler") @return(nullable)
external notificationToURL: notificationPayload => option<string> = "notificationToURL"

// Only used after the notification parser and moderation discriminator validate the payload.
external moderationPayload: notificationPayload => ModerationPush.payload = "%identity"

let navigateModeration = payload => {
  let {name, params} = ModerationPush.moderationPushDestination(payload)
  navigate({name: (name :> string), params})->ignore
}

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

@module("#/state/util")
external useCloseAllActiveElements: unit => unit => unit = "useCloseAllActiveElements"

@module("#/state/shell/reminders")
external shouldRequestEmailConfirmation: SessionAccount.t => bool = "shouldRequestEmailConfirmation"

@module("#/state/shell/reminders")
external snoozeEmailConfirmationPrompt: unit => unit = "snoozeEmailConfirmationPrompt"

@module("#/components/dialogs/EmailDialog") @scope("EmailDialogScreenID")
external verificationReminder: SettingsAccountUi.emailScreenId = "VerificationReminder"

@val @scope("global") external bundleStartTime: float = "__BUNDLE_START_TIME__"

type navigationMetadata = {previousScreen: option<string>, currentScreen: option<string>}

@module("#/analytics/metadata")
external setNavigationMetadata: navigationMetadata => unit = "setNavigationMetadata"

type loggerContext
@get external loggerContext: PostUi.logger => loggerContext = "Context"
@get external notificationsContext: loggerContext => string = "Notifications"
@send external useChild: (PostUi.logger, string) => PostUi.logger = "useChild"
@send external debug: (PostUi.logger, string, 'data) => unit = "debug"
@send external debugMessage: (PostUi.logger, string) => unit = "debug"
@send external error: (PostUi.logger, string, 'data) => unit = "error"
@send external metric: (PostUi.analytics, string, 'data) => unit = "metric"
@get external aaTest: PostUi.features => string = "AATest"
@module("#/lib/once") external useCallOnce: (unit => unit) => unit => unit = "useCallOnce"

type props = {children?: React.element, restricted?: bool}

/** Wrap components that need access to the navigation context. */
@react.componentWithProps
let make = ({?children, ?restricted}: props) => {
  let queryClient = ReactQuery.useQueryClient()
  let ax = PostUi.useAnalytics()
  let logger = PostUi.logger(ax)
  let notyLogger = useChild(logger, notificationsContext(loggerContext(logger)))
  let theme = UseColorSchemeStyle.useColorSchemeStyle(
    ReactNavigation.defaultTheme,
    ReactNavigation.darkTheme,
  )
  let {currentAccount, accounts} = SessionContexts.useSession()
  let {onPressSwitchAccount} = LeftNavUi.useAccountSwitcher()
  let {setShowLoggedOut} = LoggedOutState.useLoggedOutViewControls()
  let previousScreen = React.useRef(None)
  let emailDialogControl = SettingsAccountUi.useEmailDialogControl()
  let closeAllActiveElements = useCloseAllActiveElements()
  let linkingUrl = ExpoLinking.useLinkingUrl()
  UseLogAppQrOpen.useLogAppQrOpen(linkingUrl)

  let prepareAccountSwitch = payload => {
    storePayloadForAccountSwitch(payload)
    closeAllActiveElements()
    switch accounts->Array.find(account => account.did === recipientDid(payload)) {
    | Some(account) => onPressSwitchAccount(account, #Notification)->ignore
    | None => setShowLoggedOut(true)
    }
  }
  let belongsToAccount = payload =>
    Some(recipientDid(payload)) === currentAccount->Option.map(account => account.did)

  // Non-reactive because we need the latest hook state after async work.
  let handleChatNotification = useNonReactiveCallback(payload => {
    debug(notyLogger, "handleChatNotification", {"payload": payload})
    if !belongsToAccount(payload) {
      prepareAccountSwitch(payload)
    } else {
      let params = switch reason(payload) {
      | "chat-message" | "chat-reaction" | "chat-added-to-group" =>
        Some({pushToConversation: convoId(payload)})
      // A removed/rejected group conversation is unavailable to the recipient.
      | _ => None
      }
      dispatchNavigationAction(getMessagesNavigationAction(params))->ignore
    }
  })

  let handlePushNotificationEntry = () => {
    // Account switches remount the app; only consume a launching notification
    // once per JS runtime (APP-2338). Intent URLs are handled separately.
    if AppEnv.isNative && !didHandlePushNotificationEntry.contents {
      didHandlePushNotificationEntry := true
      if !JsValue.isTruthy(linkingUrl) {
        switch ExpoNotifications.getLastNotificationResponse() {
        | None => ()
        | Some(response) =>
          NativeControl.tryCatchSync(ExpoNotifications.clearLastNotificationResponse, rawError =>
            error(
              notyLogger,
              "handlePushNotificationEntry: error clearing notification response",
              {"error": rawError},
            )
          )
          switch getNotificationPayload(response.notification) {
          | None => ()
          | Some(payload) =>
            if !isModerationNotificationPayload(payload) {
              debug(notyLogger, "handlePushNotificationEntry: response", {"response": response})
            }
            metric(ax, "notifications:openApp", {"reason": reason(payload), "causedBoot": true})
            if isModerationNotificationPayload(payload) {
              if belongsToAccount(payload) {
                navigateModeration(moderationPayload(payload))
              } else {
                prepareAccountSwitch(payload)
              }
            } else if isChatNotificationPayload(payload) {
              handleChatNotification(payload)
            } else {
              switch notificationToURL(payload) {
              | Some("/notifications") =>
                resetToTab(#Notifications)
                debugMessage(notyLogger, "handlePushNotificationEntry: default navigate")
              | Some(path) if path !== "" =>
                let (screen, params) = Routes.router.matchPath(path)
                navigateToPath(path)->ignore
                debug(
                  notyLogger,
                  "handlePushNotificationEntry: navigate",
                  {"screen": screen, "params": params},
                )
              | _ => ()
              }
            }
          }
        }
      }
    }
  }

  let onNavigationReady = useCallOnce(() => {
    let currentScreen = getCurrentRouteName()
    setNavigationMetadata({previousScreen: currentScreen, currentScreen})
    previousScreen.current = currentScreen
    switch takeStoredModerationPush(currentAccount->Option.map(account => account.did)) {
    | Some(payload) =>
      ReactQuery.invalidateQueries(
        queryClient,
        {queryKey: ("moderation-inbox", {"did": payload.recipientDid})},
      )->ignore
      navigateModeration(payload)
    | None => ()
    }
    handlePushNotificationEntry()
    metric(ax, "router:navigate", dict{})
    switch currentAccount {
    | Some(account) if shouldRequestEmailConfirmation(account) =>
      SettingsAccountUi.openEmail(emailDialogControl, {id: verificationReminder})
      snoozeEmailConfirmationPrompt()
    | _ => ()
    }
    metric(ax, "init", {"initMs": Math.round(Timer.performanceNow() - bundleStartTime)})
    if AppEnv.isWeb {
      ExpoReferrer.getReferrerInfo()
      ->JsPromise.thenMap(referrerInfo => {
        switch referrerInfo {
        | Value(info) if info.hostname !== "bsky.app" =>
          metric(
            ax,
            "deepLink:referrerReceived",
            {
              "to": BrowserLocation.href(BrowserLocation.location),
              "referrer": info.referrer,
              "hostname": info.hostname,
            },
          )
        | _ => ()
        }
      })
      ->ignore
    }
    let features = PostUi.features(ax)
    PostUi.enabled(features, aaTest(features))->ignore
  })

  // React Navigation's legacy implicit nested navigation remains enabled until
  // all nested dispatches have migrated before SDK v8.
  <ReactNavigation.Container
    containerRef=navigationRef
    linking={!(restricted->Option.getOr(false)) ? Some(Linking.\"LINKING") : None}
    theme
    onStateChange={() => {
      let currentScreen = getCurrentRouteName()
      setNavigationMetadata({previousScreen: previousScreen.current, currentScreen})
      metric(ax, "router:navigate", {"from": previousScreen.current})
      previousScreen.current = currentScreen
    }}
    onReady=onNavigationReady
    navigationInChildEnabled=true
    children
  />
}

let \"RoutesContainer" = make
let \"FlatNavigator" = NavigationTree.\"FlatNavigator"
let \"TabsNavigator" = NavigationTree.\"TabsNavigator"
