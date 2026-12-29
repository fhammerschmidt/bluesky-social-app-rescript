module Expo = ExpoNotifications
module Payload = NotificationPayload
module Log = NotificationLogger

let defaultHandlerOptions: Expo.behavior = {
  shouldShowBanner: false,
  shouldShowList: false,
  shouldPlaySound: false,
  shouldSetBadge: true,
}

// A response may be delivered twice by the native SDK.
type handledNotification = {identifier: string, date: float}
let lastHandledNotification = ref(None)

/** Clear the tapped push and ordinary pushes without removing moderation alerts. */
let dismissOpenedPush = async (identifier, moderation) => {
  await Expo.dismissNotification(identifier)
  if !moderation {
    let presented = await Expo.getPresentedNotifications()
    let pending = presented->Array.filterMap(notification => {
      let request = Expo.request(notification)
      if request.identifier !== identifier && Payload.shouldDismissPresented(request) {
        Some(Expo.dismissNotification(request.identifier))
      } else {
        None
      }
    })
    let _ = await Promise.all(pending)
  }
}

@module("#/state/ActiveElements")
external useCloseAllActiveElements: unit => unit => unit = "useCloseAllActiveElements"

@send external metric: (PostUi.analytics, string, 'data) => unit = "metric"

let navigateToChat = (navigation, payload) => {
  ReactNavigation.dispatchWithState(navigation, state => {
    let routes = ReactNavigation.stateRoutes(state)
    if ReactNavigation.routeName(routes->Array.getUnsafe(0)) === "Messages" {
      if (
        ReactNavigation.routeName(
          routes->Array.getUnsafe(routes->Array.length - 1),
        ) === "MessagesConversation"
      ) {
        ReactNavigation.commonReset(
          ObjectSpread.copyUpdate(state, () =>
            {
              "routes": routes
              ->Array.slice(~start=0, ~end=routes->Array.length - 1)
              ->Array.concat([
                ReactNavigation.routeFromRecord({
                  name: "MessagesConversation",
                  params: {"conversation": Payload.convoId(payload)},
                }),
              ]),
            }
          ),
        )
      } else {
        ReactNavigation.commonNavigate(
          "MessagesConversation",
          {"conversation": Payload.convoId(payload)},
        )
      }
    } else {
      NavigationActions.getMessagesNavigationAction(
        Some({pushToConversation: Payload.convoId(payload)}),
        None,
        None,
      )
    }
  })
}

let useNotificationsHandler = () => {
  let ax = PostUi.useAnalytics()
  let queryClient = ReactQuery.useQueryClient()
  let logger = Log.useNotificationsChild(ax)
  let {currentAccount, accounts} = SessionAccount.useSession()
  let {onPressSwitchAccount, pendingDid} = UseAccountSwitcher.useAccountSwitcher()
  let navigation = ReactNavigation.useNavigation()
  let {currentConvoId} = CurrentConvoId.useCurrentConvoId()
  let {setShowLoggedOut} = LoggedOutState.useLoggedOutViewControls()
  let closeAllActiveElements = useCloseAllActiveElements()
  let currentDid = currentAccount->Option.map(account => account.did)

  ReactState.useEffect12(() => {
    let forCurrentAccount = payload => Some(Payload.recipientDid(payload)) === currentDid
    let invalidateModeration = did =>
      ReactQuery.invalidateQueries(
        queryClient,
        {queryKey: ("moderation-inbox", {"did": did})},
      )->ignore
    let prepareAccountSwitch = payload => {
      let pending = pendingDid->Null.toOption

      // A switch in progress cannot be redirected to another account. Preserve
      // its destination until the switch finishes.
      if (
        !(pending->Option.mapOr(false, did => did !== "" && did !== Payload.recipientDid(payload)))
      ) {
        Payload.storePayloadForAccountSwitch(Some(payload))
        if !JsValue.isTruthy(pendingDid) {
          closeAllActiveElements()
          switch accounts->Array.find(account => account.did === Payload.recipientDid(payload)) {
          | Some(account) => onPressSwitchAccount(account, #Notification)->ignore
          | None => setShowLoggedOut(true)
          }
        }
      }
    }
    let handleNotification = payload => {
      switch Payload.classify(payload) {
      | Moderation(parsed) =>
        if forCurrentAccount(payload) {
          invalidateModeration(parsed.recipientDid)
          Navigation.navigate(Payload.moderationDestination(parsed))->ignore
        } else {
          prepareAccountSwitch(payload)
        }
      | Chat(payload) =>
        Log.debug(
          logger,
          "useNotificationsHandler: handling chat notification",
          {"payload": payload},
        )
        if !forCurrentAccount(payload) {
          prepareAccountSwitch(payload)
        } else {
          switch Payload.reason(payload) {
          | "chat-message" | "chat-reaction" | "chat-added-to-group" =>
            navigateToChat(navigation, payload)
          // Removed/rejected group conversations are inaccessible to the recipient.
          | _ =>
            ReactNavigation.dispatch(
              navigation,
              NavigationActions.getMessagesNavigationAction(None, None, None),
            )
          }
        }
      | Ordinary(payload) =>
        switch Payload.notificationToURL(Nullable.make(payload)) {
        | Null.Value("/notifications") => Navigation.resetToTab(#Notifications)
        | Value(url) if url !== "" =>
          let (screen, params) = Routes.router.matchPath(url)
          Navigation.navigateToPath(url)->ignore
          Log.debug(
            logger,
            "useNotificationsHandler: navigate",
            {"screen": screen, "params": params},
          )
        | _ => ()
        }
      }
    }

    Expo.setNotificationHandler({
      handleNotification: notification => {
        let behavior: Expo.behavior = switch Payload.getNotificationPayload(notification) {
        | Null => defaultHandlerOptions
        | Value(payload) =>
          if Payload.isModerationNotificationPayload(payload) {
            invalidateModeration(Payload.recipientDid(payload))
            {
              shouldShowList: true,
              shouldShowBanner: true,
              shouldPlaySound: false,
              shouldSetBadge: false,
            }
          } else {
            Log.debug(
              logger,
              "useNotificationsHandler: incoming",
              {"reason": Payload.reason(payload)},
            )
            if Payload.isChatNotificationPayload(payload) && forCurrentAccount(payload) {
              // Removed/rejected group conversations always alert, even when viewed.
              let shouldAlert = switch Payload.reason(payload) {
              | "chat-removed-from-group" | "chat-join-request-rejected" => true
              | _ => Some(Payload.convoId(payload)) !== currentConvoId
              }
              // Android's chat channel decides the sound; Expo must allow sound
              // when showing the banner, but not when suppressing it.
              {
                shouldShowList: shouldAlert,
                shouldShowBanner: shouldAlert,
                shouldPlaySound: AppEnv.isAndroid && shouldAlert,
                shouldSetBadge: false,
              }
            } else {
              defaultHandlerOptions
            }
          }
        }
        Promise.resolve(behavior)
      },
    })

    let responseReceivedListener = Expo.addResponseListener(response => {
      let identifier = Expo.request(response.notification).identifier
      let date = Expo.notificationDate(response.notification)
      let duplicate =
        lastHandledNotification.contents->Option.mapOr(
          false,
          last => last.identifier === identifier && last.date === date,
        )
      if !duplicate {
        lastHandledNotification := Some({identifier, date})
        Log.debug(
          logger,
          "useNotificationsHandler: response received",
          {"actionIdentifier": response.actionIdentifier},
        )
        if response.actionIdentifier === Expo.defaultActionIdentifier {
          switch Payload.getNotificationPayload(response.notification) {
          | Null =>
            Log.error(
              logger,
              "useNotificationsHandler: received no payload",
              {"identifier": Expo.request(response.notification).identifier},
            )
          | Value(payload) =>
            Log.debug(logger, "User pressed a notification, opening notifications tab", dict{})
            metric(
              ax,
              "notifications:openApp",
              {"reason": Payload.reason(payload), "causedBoot": false},
            )

            // The Notifications screen chooses which notifications have been seen.
            if (
              !Payload.isChatNotificationPayload(payload) &&
              !Payload.isModerationNotificationPayload(payload)
            ) {
              Events.emitPushNotificationOpened()
            }
            if !Payload.isModerationNotificationPayload(payload) {
              Log.debug(
                logger,
                "Notifications: handleNotification",
                {"content": Expo.request(response.notification).content, "payload": payload},
              )
            }
            handleNotification(payload)
            dismissOpenedPush(identifier, Payload.isModerationNotificationPayload(payload))
            ->JsPromise.catchRaw(
              error =>
                Log.error(
                  Log.logger,
                  "useNotificationsHandler: error dismissing push",
                  {"error": error},
                ),
            )
            ->ignore
            // Clearing the native cache prevents the next account remount from
            // replaying this payload back to the previous account/chat.
            NativeControl.tryCatchSync(
              Expo.clearLastNotificationResponse,
              error =>
                Log.error(
                  Log.logger,
                  "useNotificationsHandler: error clearing notification response",
                  {"error": error},
                ),
            )
          }
        }
      }
    })

    // Replay a transferred payload only once the intended account and navigator
    // are available. The shared store is also consumed by Navigation.onReady.
    Payload.takeForAccount(currentDid, Navigation.isNavigationReady)->Option.forEach(
      handleNotification,
    )
    Some(() => Expo.removeSubscription(responseReceivedListener))
  }, (
    ax,
    logger,
    currentAccount,
    currentConvoId,
    accounts,
    closeAllActiveElements,
    currentDid,
    navigation,
    onPressSwitchAccount,
    pendingDid,
    queryClient,
    setShowLoggedOut,
  ))
}

// Keep the existing named JS API for TypeScript consumers while the pure
// canonical module is also available directly to ReScript.
let storePayloadForAccountSwitch = Payload.storePayloadForAccountSwitch
let takeStoredModerationPush = Payload.takeStoredModerationPush
let getNotificationPayload = Payload.getNotificationPayload
let isChatNotificationPayload = Payload.isChatNotificationPayload
let isModerationNotificationPayload = Payload.isModerationNotificationPayload
let notificationToURL = Payload.notificationToURL
