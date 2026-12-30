module Expo = ExpoNotifications
module Log = NotificationLogger
module Client = RescriptAtproto.Client

type registerInput = {
  serviceDid: string,
  platform: string,
  token: string,
  appId: string,
  ageRestricted: bool,
}

type unregisterInput = {serviceDid: string, platform: string, token: string, appId: string}

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external registerPush: Client.method<registerInput, unknown> = "registerPush"

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external unregisterPush: Client.method<unregisterInput, unknown> = "unregisterPush"

@module("#/lib/constants") external notificationService: string = "NOTIF_SERVICE"
@module("#/lib/constants") external appViewDid: string = "PUBLIC_APPVIEW_DID"
@module("#/lib/constants") external stagingAppViewDid: string = "PUBLIC_STAGING_APPVIEW_DID"

@module("#/lib/async/retry")
external networkRetry: (int, unit => promise<unit>, float) => promise<unit> = "networkRetry"

@get @return(nullable) external accountService: SessionAccount.t => option<string> = "service"

let appId = "xyz.blueskyweb.app"
let retryDelay = 5000.
let latestRegistration = ref(0)

// Invalidates a pending retry on logout, client recovery or age-restriction changes.
let cancelPendingRetry = () => latestRegistration := latestRegistration.contents + 1

let appViewForService = service =>
  if service->Option.mapOr(false, service => String.includes(service, "staging")) {
    stagingAppViewDid
  } else {
    appViewDid
  }

type registration = {
  client: Client.t,
  currentAccount: SessionAccount.t,
  token: Expo.devicePushToken,
  isAgeRestricted: bool,
}

type registrationRequest = {token: Expo.devicePushToken, isAgeRestricted: bool}

let registerPushToken = NativeControl.createAwaitGuard(
  ({client, currentAccount, token, isAgeRestricted}: registration) => {
    let payload: registerInput = {
      serviceDid: appViewForService(accountService(currentAccount)),
      platform: (NativeApi.Platform.os :> string),
      token: Expo.tokenData(token),
      appId,
      ageRestricted: isAgeRestricted,
    }
    Log.debug(Log.logger, "registerPushToken: registering", JsObject.copy(payload))
    cancelPendingRetry()
    let registration = latestRegistration.contents
    networkRetry(
      2,
      async () => {
        // A newer registration wins over an older retry.
        if registration === latestRegistration.contents {
          let _ = await Client.callWithService(
            client,
            registerPush,
            payload,
            {service: notificationService},
          )
        }
      },
      retryDelay,
    )
  },
  () => Log.debugMessage(Log.logger, "registerPushToken: success"),
  error => {
    if !NetworkError.isNetworkError(JsValue.toUnknown(error)) {
      Log.warn(Log.logger, "registerPushToken: failed", {"safeMessage": error})
    }
  },
)

let registerPushTokenDebounced = Debounce.unary(registerPushToken, 100)

/** Register only when an account is available. The debounce also handles token-listener races. */
let useRegisterPushToken = () => {
  let client = SessionContexts.usePdsClient()
  let {currentAccount} = SessionContexts.useSession()
  React.useCallback2(({token, isAgeRestricted}: registrationRequest) =>
    switch currentAccount {
    | None => None
    | Some(currentAccount) =>
      registerPushTokenDebounced({client, currentAccount, token, isAgeRestricted})
    }
  , (client, currentAccount))
}

// Permissions and their diagnostic are outside the native catch. Only a token
// request failure is handled here, preserving the actual SDK rejection value.
let getPushToken = NativeControl.createPreparedAwaitRecovery(
  () => ref(false),
  _ => Some(Expo.getPermissionsAsync),
  (granted, permissions: Expo.permissions) => {
    granted := permissions.granted
    Log.debug(Log.logger, "getPushToken", {"granted": permissions.granted})
  },
  granted => granted.contents ? Expo.getDevicePushToken() : Promise.resolve(None),
  (_, token) => token,
  (_, error) => {
    Log.debug(Log.logger, "getPushToken: failed", {"safeMessage": error})
    None
  },
)

let logToken = (message, token) =>
  switch token->Option.flatMap(token => Nullable.make(token)->Nullable.toOption) {
  | Some(token) => Log.debug(Log.logger, message, {"token": token})
  | None => Log.debug(Log.logger, message, {"token": "undefined"})
  }

type getAndRegisterOptions = {isAgeRestricted?: bool}

/** The native token listener can miss a lookup; register the returned token too. */
let useGetAndRegisterPushToken = () => {
  let aa = AgeAssuranceContext.useAgeAssurance()
  let registerPushToken = useRegisterPushToken()
  React.useCallback2(async (options: option<getAndRegisterOptions>) => {
    if !AppEnv.isNative || AppEnv.isDev {
      None
    } else {
      let token = await getPushToken()
      logToken("useGetAndRegisterPushToken", token)
      switch token {
      | Some(token) if JsValue.isTruthy(token) =>
        let isAgeRestricted =
          options
          ->Option.flatMap(options => options.isAgeRestricted)
          ->Option.getOr(aa.state.access !== aa.accessValues.full)
        registerPushToken({token, isAgeRestricted})->ignore
      | _ => ()
      }
      token
    }
  }, (registerPushToken, aa))
}

/** Re-register on account, client or age-restriction changes, not unrelated data loads. */
let useNotificationsRegistration = () => {
  let {currentAccount} = SessionContexts.useSession()
  let client = SessionContexts.usePdsClient()
  let registerPushToken = useRegisterPushToken()
  let aa = AgeAssuranceContext.useAgeAssurance()
  let did = currentAccount->Option.map(account => account.did)
  let isAgeRestricted = aa.state.access !== aa.accessValues.full
  let onToken = ReactState.useEffectEvent2((token, isAgeRestricted) =>
    registerPushToken({token, isAgeRestricted})->ignore
  )
  React.useEffect3(() => {
    if !JsValue.isTruthy(did) {
      None
    } else {
      Log.debugMessage(Log.logger, "useNotificationsRegistration")
      let stale = ref(false)
      if AppEnv.isNative && !AppEnv.isDev {
        getPushToken()
        ->JsPromise.thenDo(token => {
          logToken("useNotificationsRegistration: token", token)
          switch token {
          | Some(token) if JsValue.isTruthy(token) && !stale.contents =>
            onToken(token, isAgeRestricted)
          | _ => ()
          }
        })
        ->ignore
      }
      let subscription = Expo.addPushTokenListener(token => {
        onToken(token, isAgeRestricted)
        Log.debug(Log.logger, "addPushTokenListener callback", {"token": token})
      })
      Some(
        () => {
          stale := true
          cancelPendingRetry()
          Expo.removeSubscription(subscription)
        },
      )
    }
  }, (did, client, isAgeRestricted))
}

// Android may still report canAskAgain after an in-app denial; prompt only once
// per JS runtime, including across login/home transitions.
let hasRequestedPermissionsThisSession = ref(false)
type context = [#StartOnboarding | #AfterOnboarding | #Login | #Home]
@send external metric: (PostUi.analytics, string, 'data) => unit = "metric"

let useRequestNotificationsPermission = () => {
  let ax = PostUi.useAnalytics()
  let {currentAccount} = SessionContexts.useSession()
  let getAndRegisterPushToken = useGetAndRegisterPushToken()
  async (context: context) => {
    let permissions = await Expo.getPermissionsAsync()
    let blocked = switch Nullable.make(permissions) {
    | Value(permissions) =>
      permissions.status === Some(#granted) ||
        (permissions.status === Some(#denied) && !permissions.canAskAgain)
    | _ => false
    }
    if (
      AppEnv.isNative &&
      !blocked &&
      context !== #AfterOnboarding &&
      !(context === #Home && currentAccount === None) &&
      !hasRequestedPermissionsThisSession.contents
    ) {
      hasRequestedPermissionsThisSession := true
      // Passing options disables Expo's default true flags; retain them and
      // expose the in-app settings link in iOS system Settings.
      let response = await Expo.requestPermissionsAsync({
        ios: {
          allowAlert: true,
          allowBadge: true,
          allowSound: true,
          provideAppNotificationSettings: true,
        },
      })
      metric(ax, "notifications:request", {"context": context, "status": response.status})
      if response.granted {
        switch currentAccount {
        | Some(_) => getAndRegisterPushToken(None)->ignore
        | None => getPushToken()->ignore
        }
      }
    }
  }
}

let decrementBadgeCount = async by => {
  if AppEnv.isNative {
    let current = await Expo.getBadgeCount()
    let count = current - by
    let count = count < 0. ? 0. : count
    await ExpoBackgroundNotificationHandler.setBadgeCount(count)
    let _ = await Expo.setBadgeCount(count)
  }
}

let resetBadgeCount = async () => {
  await ExpoBackgroundNotificationHandler.setBadgeCount(0.)
  let _ = await Expo.setBadgeCount(0.)
}

let unregister = NativeControl.createAwaitGuard(
  async (clients: array<SessionUtil.temporaryClient>) => {
    switch await getPushToken() {
    | Some(token) if JsValue.isTruthy(token) =>
      for client of Array.asIterable(clients) {
        let {client, service, handle} = client
        let payload: unregisterInput = {
          serviceDid: appViewForService(Some(service)),
          platform: (NativeApi.Platform.os :> string),
          token: Expo.tokenData(token),
          appId,
        }
        let _ = await Client.callWithService(
          client,
          unregisterPush,
          payload,
          {service: notificationService},
        )
        Log.debugMessage(Log.logger, "Push token unregistered for " ++ handle)
      }
    | _ => Log.debugMessage(Log.logger, "Tried to unregister push token, but could not find one")
    }
  },
  () => (),
  error => Log.debug(Log.logger, "Failed to unregister push token", {"message": error}),
)

let unregisterPushToken = clients => AppEnv.isNative ? unregister(clients) : Promise.resolve()
