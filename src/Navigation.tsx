import {useRef} from 'react'
import * as Linking from 'expo-linking'
import * as Notifications from 'expo-notifications'
import {Referrer} from '@bsky.app/expo-bluesky-swiss-army'
import {
  CommonActions,
  createNavigationContainerRef,
  DarkTheme,
  DefaultTheme,
  type NavigationAction,
  NavigationContainer,
  StackActions,
} from '@react-navigation/native'
import {useQueryClient} from '@tanstack/react-query'

import {timeout} from '#/lib/async/timeout'
import {useAccountSwitcher} from '#/lib/hooks/useAccountSwitcher'
import {useColorSchemeStyle} from '#/lib/hooks/useColorSchemeStyle'
import {useNonReactiveCallback} from '#/lib/hooks/useNonReactiveCallback'
import {
  type ChatNotificationPayload,
  getNotificationPayload,
  isChatNotificationPayload,
  isModerationNotificationPayload,
  notificationToURL,
  storePayloadForAccountSwitch,
  takeStoredModerationPush,
} from '#/lib/hooks/useNotificationHandler'
import {moderationPushDestination} from '#/lib/notifications/moderationPush'
import {useCallOnce} from '#/lib/once'
import {getNavigationActionFromPath, LINKING} from '#/lib/routes/linking'
import {
  getCommonNavigationAction,
  getMessagesNavigationAction,
  getTabNavigationAction,
  getTabResetAction,
} from '#/lib/routes/navigation'
import {FlatNavigator, TabsNavigator} from '#/lib/routes/NavigationTree'
import {
  type CommonNavigationDestination,
  type RootNavigatorParams,
} from '#/lib/routes/types'
import {useSession} from '#/state/session'
import {useLoggedOutViewControls} from '#/state/shell/loggedOutState'
import {
  shouldRequestEmailConfirmation,
  snoozeEmailConfirmationPrompt,
} from '#/state/shell/reminders'
import {useCloseAllActiveElements} from '#/state/util'
import {
  EmailDialogScreenID,
  useEmailDialogControl,
} from '#/components/dialogs/EmailDialog'
import {useAnalytics} from '#/analytics'
import {setNavigationMetadata} from '#/analytics/metadata'
import {IS_NATIVE, IS_WEB} from '#/env'
import {useLogAppQrOpen} from '#/features/appQrCard/useLogAppQrOpen'
import {router} from '#/routes'

const navigationRef = createNavigationContainerRef<RootNavigatorParams>()

let didHandlePushNotificationEntry = false

/** Wrap components that need access to the navigation context. */
function RoutesContainer({
  children,
  restricted = false,
}: React.PropsWithChildren<{restricted?: boolean}>) {
  const queryClient = useQueryClient()
  const ax = useAnalytics()
  // eslint-disable-next-line react-compiler/react-compiler
  const notyLogger = ax.logger.useChild(ax.logger.Context.Notifications)
  const theme = useColorSchemeStyle(DefaultTheme, DarkTheme)
  const {currentAccount, accounts} = useSession()
  const {onPressSwitchAccount} = useAccountSwitcher()
  const {setShowLoggedOut} = useLoggedOutViewControls()
  const previousScreen = useRef<string | undefined>(undefined)
  const emailDialogControl = useEmailDialogControl()
  const closeAllActiveElements = useCloseAllActiveElements()
  const linkingUrl = Linking.useLinkingURL()
  useLogAppQrOpen(linkingUrl)

  /**
   * Handle navigation to the messages tab, or prepares for account switch.
   *
   * Non-reactive because we need the latest data from some hooks
   * after an async call - sfn
   */
  const handleChatNotification = useNonReactiveCallback(
    (payload: ChatNotificationPayload) => {
      notyLogger.debug(`handleChatNotification`, {payload})

      if (payload.recipientDid !== currentAccount?.did) {
        // handled in useNotificationHandler after account switch finishes
        storePayloadForAccountSwitch(payload)
        closeAllActiveElements()

        const account = accounts.find(a => a.did === payload.recipientDid)
        if (account) {
          void onPressSwitchAccount(account, 'Notification')
        } else {
          setShowLoggedOut(true)
        }
      } else if (
        payload.reason === 'chat-message' ||
        payload.reason === 'chat-reaction' ||
        payload.reason === 'chat-added-to-group'
      ) {
        // chat-added-to-group routes to the convo because the recipient was
        // just added and now has access.
        void dispatchNavigationAction(
          getMessagesNavigationAction({pushToConversation: payload.convoId}),
        )
      } else {
        // chat-removed-from-group, chat-join-request-rejected: the convo is
        // no longer accessible to the recipient, so just open the list.
        void dispatchNavigationAction(getMessagesNavigationAction())
      }
    },
  )

  function handlePushNotificationEntry() {
    if (!IS_NATIVE) return

    // Only consume a launching notification once per JS runtime. Account
    // switches remount the entire tree (see `key={currentAccount?.did}` in
    // `App.native.tsx`), which re-fires `onNavigationReady` and would
    // otherwise re-process whatever `getLastNotificationResponse` still has
    // cached natively (APP-2338).
    if (didHandlePushNotificationEntry) return
    didHandlePushNotificationEntry = true

    // intent urls are handled by `useIntentHandler`
    if (linkingUrl) return

    const notificationResponse = Notifications.getLastNotificationResponse()

    if (notificationResponse) {
      // Clear the last notification response to ensure it's not used again
      try {
        Notifications.clearLastNotificationResponse()
      } catch (error) {
        notyLogger.error(
          `handlePushNotificationEntry: error clearing notification response`,
          {error},
        )
      }

      const payload = getNotificationPayload(notificationResponse.notification)

      if (payload && !isModerationNotificationPayload(payload)) {
        notyLogger.debug(`handlePushNotificationEntry: response`, {
          response: notificationResponse,
        })
      }

      if (payload) {
        ax.metric('notifications:openApp', {
          reason: payload.reason,
          causedBoot: true,
        })

        if (isModerationNotificationPayload(payload)) {
          if (payload.recipientDid !== currentAccount?.did) {
            storePayloadForAccountSwitch(payload)
            closeAllActiveElements()
            const account = accounts.find(a => a.did === payload.recipientDid)
            if (account) void onPressSwitchAccount(account, 'Notification')
            else setShowLoggedOut(true)
          } else {
            void navigate(moderationPushDestination(payload))
          }
        } else if (isChatNotificationPayload(payload)) {
          handleChatNotification(payload)
        } else {
          const path = notificationToURL(payload)

          if (path === '/notifications') {
            resetToTab('Notifications')
            notyLogger.debug(`handlePushNotificationEntry: default navigate`)
          } else if (path) {
            const [screen, params] = router.matchPath(path)
            void navigateToPath(path)
            notyLogger.debug(`handlePushNotificationEntry: navigate`, {
              screen,
              params,
            })
          }
        }
      }
    }
  }

  const onNavigationReady = useCallOnce(() => {
    const currentScreen = getCurrentRouteName()
    setNavigationMetadata({
      previousScreen: currentScreen,
      currentScreen,
    })
    previousScreen.current = currentScreen

    const pendingModerationPush = takeStoredModerationPush(currentAccount?.did)
    if (pendingModerationPush) {
      void queryClient.invalidateQueries({
        queryKey: [
          'moderation-inbox',
          {did: pendingModerationPush.recipientDid},
        ],
      })
      void navigate(moderationPushDestination(pendingModerationPush))
    }
    handlePushNotificationEntry()

    ax.metric('router:navigate', {})

    if (currentAccount && shouldRequestEmailConfirmation(currentAccount)) {
      emailDialogControl.open({
        id: EmailDialogScreenID.VerificationReminder,
      })
      snoozeEmailConfirmationPrompt()
    }

    ax.metric('init', {
      initMs: Math.round(
        // @ts-expect-error Emitted by Metro in the bundle prelude
        performance.now() - global.__BUNDLE_START_TIME__,
      ),
    })

    if (IS_WEB) {
      void Referrer.getReferrerInfo().then(referrerInfo => {
        if (referrerInfo && referrerInfo.hostname !== 'bsky.app') {
          ax.metric('deepLink:referrerReceived', {
            to: window.location.href,
            referrer: referrerInfo?.referrer,
            hostname: referrerInfo?.hostname,
          })
        }
      })
    }

    // temp, just testing
    void ax.features.enabled(ax.features.AATest)
  })

  return (
    <NavigationContainer
      ref={navigationRef}
      linking={restricted ? undefined : LINKING}
      theme={theme}
      onStateChange={() => {
        const currentScreen = getCurrentRouteName()
        // do this before metric
        setNavigationMetadata({
          previousScreen: previousScreen.current,
          currentScreen,
        })
        ax.metric('router:navigate', {from: previousScreen.current})
        previousScreen.current = currentScreen
      }}
      onReady={onNavigationReady}
      // WARNING: Implicit navigation to nested navigators is depreciated in React Navigation 7.x
      // However, there's a fair amount of places we do that, especially in when popping to the top of stacks.
      // See BottomBar.tsx for an example of how to handle nested navigators in the tabs correctly.
      // I'm scared of missing a spot (esp. with push notifications etc) so let's enable this legacy behaviour for now.
      // We will need to confirm we handle nested navigators correctly by the time we migrate to React Navigation 8.x
      // -sfn
      navigationInChildEnabled>
      {children}
    </NavigationContainer>
  )
}

function getCurrentRouteName() {
  if (navigationRef.isReady()) {
    return navigationRef.getCurrentRoute()?.name
  } else {
    return undefined
  }
}

function isNavigationReady() {
  return navigationRef.isReady()
}

/**
 * These helpers can be used from outside of the RoutesContainer
 * (eg in the state models).
 */

function navigate(destination: CommonNavigationDestination) {
  const state = navigationRef.isReady()
    ? navigationRef.getRootState()
    : undefined
  if (state?.routeNames.includes(destination.name)) {
    return dispatchNavigationAction(
      CommonActions.navigate(destination.name, destination.params),
    )
  }
  return dispatchNavigationAction(getCommonNavigationAction(destination, state))
}

/** Reuse the container's linking rules for notification URLs. */
function navigateToPath(path: string) {
  const action = getNavigationActionFromPath(path)
  if (action) return dispatchNavigationAction(action)
  return Promise.resolve()
}

function dispatchNavigationAction(action: NavigationAction) {
  if (navigationRef.isReady()) {
    return Promise.race([
      new Promise<void>(resolve => {
        const handler = () => {
          resolve()
          navigationRef.removeListener('state', handler)
        }
        navigationRef.addListener('state', handler)

        navigationRef.dispatch(action)
      }),
      timeout(1e3),
    ])
  }
  return Promise.resolve()
}

function resetToTab(tabName: 'Home' | 'Search' | 'Messages' | 'Notifications') {
  if (navigationRef.isReady()) {
    void dispatchNavigationAction(getTabNavigationAction(tabName))
    if (navigationRef.canGoBack()) {
      navigationRef.dispatch(StackActions.popToTop()) //we need to check .canGoBack() before calling it
    }
  }
}

// returns a promise that resolves after the state reset is complete
function reset(): Promise<void> {
  if (navigationRef.isReady()) {
    navigationRef.dispatch(getTabResetAction('Home'))
    return Promise.race([
      timeout(1e3),
      new Promise<void>(resolve => {
        const handler = () => {
          resolve()
          navigationRef.removeListener('state', handler)
        }
        navigationRef.addListener('state', handler)
      }),
    ])
  } else {
    return Promise.resolve()
  }
}

export {
  FlatNavigator,
  isNavigationReady,
  navigate,
  navigateToPath,
  reset,
  resetToTab,
  RoutesContainer,
  TabsNavigator,
}
