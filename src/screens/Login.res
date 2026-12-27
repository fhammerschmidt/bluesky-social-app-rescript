type props = {onPressBack: unit => unit, onPressCreateAccount: unit => unit}
type form = [#login | #chooseAccount | #forgotPassword | #setNewPassword | #passwordUpdated]

// Visual transition direction is the order of the screens, not enum order.
let formOrder = (form: form) =>
  switch form {
  | #chooseAccount => 0
  | #login => 1
  | #forgotPassword => 2
  | #setNewPassword => 3
  | #passwordUpdated => 4
  }

let formKey = (form: form) =>
  switch form {
  | #login => "0"
  | #chooseAccount => "1"
  | #forgotPassword => "2"
  | #setNewPassword => "3"
  | #passwordUpdated => "4"
  }

@react.componentWithProps
let make = ({onPressBack, onPressCreateAccount}: props) => {
  let {translate: l} = Lingui.useLingui()
  let failedAttemptCountRef = React.useRef(0)
  let (startTime, _) = ReactState.useLazyFloatState(() => Date.now())
  let {accounts} = SessionAccount.useSession()
  let {?requestedAccountSwitchTo} = LoginRootUi.useLoggedOutView()
  let requestedAccount =
    JsArray.findRaw(accounts, account =>
      Some(account.SessionAccount.did) === requestedAccountSwitchTo
    )->Nullable.toOption
  let (error, setError) = ReactState.useStringState("")
  let (serviceUrl, setServiceUrl) = ReactState.useStringState(
    switch requestedAccount {
    | Some(account) if account.service != "" => account.service
    | _ => LoginFormUi.defaultService
    },
  )
  let (initialHandle, setInitialHandle) = ReactState.useStringState(
    requestedAccount->Option.map(account => account.SessionAccount.handle)->Option.getOr(""),
  )
  let (currentForm, setCurrentForm) = ReactState.useVariantState(
    (
      switch requestedAccount {
      | Some(_) => #login
      | None if Array.length(accounts) > 0 => #chooseAccount
      | None => #login
      }: form
    ),
  )
  let (screenTransitionDirection, setScreenTransitionDirection) = ReactState.useVariantState(
    #Forward,
  )
  let analytics = PostUi.useAnalytics()
  let query = Service.useServiceQuery(serviceUrl)
  let serviceDescription = ReactQuery.fullData(query)
  let serviceError = ReactQuery.fullRawError(query)
  let refetchService = ReactQuery.fullRefetch(query)

  let gotoForm = form => {
    setError("")
    setScreenTransitionDirection(formOrder(currentForm) < formOrder(form) ? #Forward : #Backward)
    setCurrentForm(form)
  }
  let onSelectAccount = account => {
    switch account {
    | Some(account) if account.SessionAccount.service != "" => setServiceUrl(account.service)
    | _ => ()
    }
    setInitialHandle(
      account->Option.map(account => account.SessionAccount.handle)->Option.getOr(""),
    )
    gotoForm(#login)
  }

  React.useEffect4(() => {
    if JsValue.isTruthy(serviceError) {
      setError(
        l(Lingui.msgTag`Unable to contact your service. Please check your Internet connection.`),
      )
      LoginFormUi.warn(
        `Failed to fetch service description for ${serviceUrl}`,
        {error: JsValue.toString(serviceError)},
      )
      PostUi.metric(analytics, "signin:hostingProviderFailedResolution", dict{})
    } else {
      setError("")
    }
    None
  }, (serviceError, serviceUrl, l, analytics))

  let onPressForgotPassword = () => {
    gotoForm(#forgotPassword)
    PostUi.metric(analytics, "signin:forgotPasswordPressed", dict{})
  }
  let handlePressBack = () => {
    onPressBack()
    setScreenTransitionDirection(#Backward)
    PostUi.metric(
      analytics,
      "signin:backPressed",
      dict{
        "failedAttemptsCount": JsValue.toUnknown(failedAttemptCountRef.current),
      },
    )
  }
  let onAttemptSuccess = () =>
    PostUi.metric(
      analytics,
      "signin:success",
      dict{
        "isUsingCustomProvider": JsValue.toUnknown(serviceUrl != LoginFormUi.defaultService),
        "timeTakenSeconds": JsValue.toUnknown(Math.round((Date.now() - startTime) / 1000.)),
        "failedAttemptsCount": JsValue.toUnknown(failedAttemptCountRef.current),
      },
    )
  let onAttemptFailed = () => failedAttemptCountRef.current = failedAttemptCountRef.current + 1

  let (title, description, goBack, content) = switch currentForm {
  | #login =>
    let goBack = () => Array.length(accounts) > 0 ? gotoForm(#chooseAccount) : handlePressBack()
    (
      l(Lingui.msgTag`Sign in`),
      l(Lingui.msgTag`Enter your username and password`),
      Some(goBack),
      <LoginForm
        error
        serviceUrl
        serviceDescription
        initialHandle
        setError
        onAttemptFailed
        onAttemptSuccess
        setServiceUrl
        onPressBack=goBack
        onPressForgotPassword
        onPressRetryConnect={() => refetchService()->ignore}
        onPressCreateAccount
      />,
    )
  | #chooseAccount => (
      l(Lingui.msgTag`Sign in`),
      l(Lingui.msgTag`Select from an existing account`),
      Some(handlePressBack),
      <ChooseAccountForm onSelectAccount onPressBack=handlePressBack />,
    )
  | #forgotPassword =>
    let goBack = () => gotoForm(#login)
    (
      l(Lingui.msgTag`Forgot Password`),
      l(Lingui.msgTag`Let's get your password reset!`),
      Some(goBack),
      <ForgotPasswordForm
        error
        serviceUrl
        serviceDescription
        setError
        setServiceUrl
        onPressBack=goBack
        onEmailSent={() => gotoForm(#setNewPassword)}
      />,
    )
  | #setNewPassword =>
    let goBack = () => gotoForm(#forgotPassword)
    (
      l(Lingui.msgTag`Forgot Password`),
      l(Lingui.msgTag`Let's get your password reset!`),
      Some(goBack),
      <SetNewPasswordForm
        error
        serviceUrl
        setError
        onPressBack=goBack
        onPasswordSet={() => gotoForm(#passwordUpdated)}
      />,
    )
  | #passwordUpdated => (
      l(Lingui.msgTag`Password updated`),
      l(Lingui.msgTag`You can now sign in with your new password.`),
      None,
      <PasswordUpdatedForm onPressNext={() => gotoForm(#login)} />,
    )
  }
  let navigation = switch goBack {
  | Some(goBack) => Null.Value(({goBack: goBack}: LoginRootUi.navigation))
  | None => Null.null
  }

  <LoginRootUi.Navigation value=navigation>
    <NativeKeyboardController.AvoidingView
      testID="signIn" behavior=#padding style=RescriptUi.flex1 automaticOffset=true
    >
      <LoginRootUi.Header.Outer>
        <LoginRootUi.Header.BackButton />
        <LoginRootUi.Header.Content />
        <LoginRootUi.Header.Slot />
      </LoginRootUi.Header.Outer>
      <SignupRootUi.LoggedOutLayout leadin="" title description scrollable=true>
        <Reanimated.LayoutConfig skipEntering=true>
          <ScreenTransitionUi
            key={formKey(currentForm)} direction=screenTransitionDirection style=RescriptUi.flex1
          >
            {content}
          </ScreenTransitionUi>
        </Reanimated.LayoutConfig>
      </SignupRootUi.LoggedOutLayout>
    </NativeKeyboardController.AvoidingView>
  </LoginRootUi.Navigation>
}

let \"Login" = make
