module Client = RescriptAtproto.Client
module PasswordSession = RescriptAtproto.PasswordSession
@module("#/lib/constants") external isProdService: string => unknown = "IS_PROD_SERVICE"

@module("#/state/shell/reminders")
external snoozeEmailConfirmationPrompt: unit => unit = "snoozeEmailConfirmationPrompt"

@module("#/state/birthdate")
external snoozeBirthdate: string => unit = "snoozeBirthdateUpdateAllowedForDid"

@module("#/logger") @scope("logger") external logInfo: string => unit = "info"
@module("#/logger") @scope("logger") external logError: string => unit = "error"

type input = {
  service: string,
  email: string,
  password: string,
  handle: string,
  birthDate: Date.t,
  inviteCode?: string,
  verificationPhone?: string,
  verificationCode?: string,
}

type createOptions = {...SessionCore.hooks, service: string}

// SDK consumes the same hook fields and additional app arm/kill properties.
external sdkOptions: createOptions => PasswordSession.createAccountOptions<
  Fetch.input,
  Fetch.init,
  Fetch.response,
> = "%identity"

let snapshotNewAccount = (session, email) => {
  let account = SessionCore.sessionDataToSessionAccountOrThrow(session)
  {
    ...account,
    email: account.email->Option.getOr(email),
    emailConfirmed: account.emailConfirmed->Option.getOr(false),
    emailAuthFactor: account.emailAuthFactor->Option.getOr(false),
    active: account.active->Option.getOr(true),
  }
}

let retryPostSignupTask = (description, retries, task) =>
  RetryInterop.networkRetry(retries, task)->JsPromise.catchValue(reason => {
    logInfo(`createSessionBundleAndCreateAccount: failed to ${description}`)
    JsExn.throw(reason)
  })

let savePersonalDetails = (client, birthDate) =>
  retryPostSignupTask("set birthDate", 3.0, () =>
    Client.call(client, BskyPreferences.setPersonalDetails, {birthDate: birthDate})
  )

type profileInput = {handle: string, createdAt: string, isProd: bool}

let initializeProfile = (client, {handle, createdAt, isProd}: profileInput) =>
  retryPostSignupTask("set initial profile", 3.0, () =>
    Client.call(client, BskyProfile.upsertProfileSync, prev => {
      let next: BskyProfile.record = switch prev {
      | Nullable.Value(value) => value
      | _ => {}
      }
      if isProd {
        next.displayName = Some(handle)
        next.createdAt = Some(createdAt)
      } else {
        next.createdAt =
          switch next.createdAt {
          | Some(createdAt) if createdAt !== "" => Some(createdAt)
          | _ => Some(RescriptAtproto.Syntax.toDatetimeString(Date.make()))
          }
      }
      next
    })
  )

let initializeSavedFeeds = client =>
  retryPostSignupTask("set initial feeds", 1.0, () => {
    let discover = DefaultSavedFeeds.withId(DefaultSavedFeeds.discover)
    let timeline = DefaultSavedFeeds.withId(DefaultSavedFeeds.timeline)
    Client.call(client, BskyPreferences.overwriteSavedFeeds, [discover, timeline])
  })

let restrictChatAfterAgeAssurance = (ageAssurance, client, did) =>
  ageAssurance->JsPromise.thenDo(_ => {
    switch AgeAssuranceState.unsafeGetAndComputeAgeAssurance({did: did}).flags {
    | Some(flags) if flags.chatDisabled || flags.groupChatDisabled =>
      RestrictChatSettings.restrictChatSettings({
        client,
        restrictIncoming: flags.chatDisabled,
        restrictGroupInvites: flags.groupChatDisabled,
      })->ignore
    | _ => ()
    }
  })

let reportPostSignupFailures = async tasks => {
  let results = await JsPromise.allSettledTyped(tasks)
  if (
    results->Array.some(result =>
      switch result {
      | JsPromise.Rejected(_) => true
      | _ => false
      }
    )
  ) {
    logError("session: createSessionBundleAndCreateAccount failed to save post-signup settings")
  }
}

let createSessionBundleAndCreateAccount = async (
  {
    service,
    email,
    password,
    handle,
    birthDate,
    ?inviteCode,
    ?verificationPhone,
    ?verificationCode,
  }: input,
  onSessionChange,
) => {
  let (deferred, getBundle) = SessionCore.deferredBundle()
  let accountDid = ref("")
  let hooks = SessionCore.makeSessionHooks({
    onSessionChange,
    getBundle,
    getDid: () => accountDid.contents,
  })
  let {fetch, ?onUpdated, ?onDeleted, ?onUpdateFailure, arm, kill} = hooks
  let options: createOptions = {fetch, ?onUpdated, ?onDeleted, ?onUpdateFailure, arm, kill, service}
  let session = await PasswordSession.createAccount(
    {email, password, handle, ?inviteCode, ?verificationPhone, ?verificationCode},
    sdkOptions(options),
  )
  let bundle = SessionCore.buildBundle(session, None)
  deferred := Some(bundle)
  SessionCore.registerBundleKillSwitch(bundle, hooks.kill)
  let earlyAccount = snapshotNewAccount(session, email)
  accountDid := earlyAccount.did
  let gates = SessionCore.refreshGates({strategy: #"prefer-fresh-gates"})
  SessionCore.configureModeration(bundle, earlyAccount)
  let createdAt = RescriptAtproto.Syntax.toDatetimeString(Date.make())
  let birthdate = Date.toISOString(birthDate)
  Data.setCreatedAtForDid({did: earlyAccount.did, createdAt})
  Data.setBirthdateForDid({did: earlyAccount.did, birthdate})
  snoozeBirthdate(earlyAccount.did)
  let pdsClient = bundle.pdsClient
  let aa = SessionCore.prefetchAge(bundle)
  // The TS predicate returns an empty string for empty input; use native truthiness.
  let isProd = JsValue.isTruthy(isProdService(service))
  let personalDetails = savePersonalDetails(pdsClient, birthDate)
  let profile = initializeProfile(pdsClient, {handle, createdAt, isProd})
  let tasks = if isProd {
    let feeds = initializeSavedFeeds(pdsClient)
    let chat = restrictChatAfterAgeAssurance(aa, pdsClient, earlyAccount.did)
    [personalDetails, profile, feeds, chat]
  } else {
    [personalDetails, profile]
  }
  reportPostSignupFailures(tasks)->ignore
  NativeControl.tryCatchSync(snoozeEmailConfirmationPrompt, reason =>
    SessionCore.logFailure(reason, "session: failed snoozeEmailConfirmationPrompt")
  )
  let account = await SessionCore.finishPreparation(bundle, Promise.all2((gates, aa)), () =>
    snapshotNewAccount(session, email)
  )
  hooks.arm()
  {SessionCore.account, bundle}
}
