type step = | @as(0) Info | @as(1) Handle | @as(2) Captcha
// Keep the numeric representation used by the existing TS view and analytics.
// (Exact constructor encoding verified before migration.)

type serviceDescription = RescriptAtproto.Server.describeServer
type submitTask = {verificationCode: option<string>, mutable mutableProcessed: bool}
type errorField = [#"invite-code" | #email | #handle | #password | #"date-of-birth"]

type state = {
  analytics: option<PostUi.analytics>,
  hasPrev: bool,
  activeStep: step,
  screenTransitionDirection: [#Forward | #Backward],
  serviceUrl: string,
  serviceDescription: option<serviceDescription>,
  userDomain: string,
  dateOfBirth: option<Date.t>,
  email: string,
  password: string,
  inviteCode: string,
  handle: string,
  error: string,
  errorField: option<errorField>,
  isLoading: bool,
  pendingSubmit: Null.t<submitTask>,
  signupStartTime: float,
  fieldErrors: dict<float>,
  backgroundCount: float,
}

@tag("type")
type action =
  | @as("setAnalytics") SetAnalytics({value: PostUi.analytics})
  | @as("prev") Prev({})
  | @as("next") Next({})
  | @as("finish") Finish({})
  | @as("setStep") SetStep({value: step})
  | @as("setServiceUrl") SetServiceUrl({value: string})
  | @as("setServiceDescription") SetServiceDescription({value: option<serviceDescription>})
  | @as("setEmail") SetEmail({value: string})
  | @as("setPassword") SetPassword({value: string})
  | @as("setDateOfBirth") SetDateOfBirth({value: option<Date.t>})
  | @as("setInviteCode") SetInviteCode({value: string})
  | @as("setHandle") SetHandle({value: string})
  | @as("setError") SetError({value: string, field?: errorField})
  | @as("clearError") ClearError({})
  | @as("setIsLoading") SetIsLoading({value: bool})
  | @as("submit") Submit({task: submitTask})
  | @as("incrementBackgroundCount") IncrementBackgroundCount({})

@module("#/lib/constants") external defaultService: string = "DEFAULT_SERVICE"
@module("#/lib/strings/time") external getAge: Date.t => float = "getAge"
@send external debugState: (PostUi.logger, string, state) => unit = "debug"
@send external debugStep: (PostUi.logger, string, {"activeStep": step}) => unit = "debug"

@unboxed type enumValue = Numeric(int) | Label(string)

let \"SignupStep" = dict{
  "0": Label("INFO"),
  "1": Label("HANDLE"),
  "2": Label("CAPTCHA"),
  "INFO": Numeric(0),
  "HANDLE": Numeric(1),
  "CAPTCHA": Numeric(2),
}

let initialState: state = {
  analytics: None,
  hasPrev: false,
  activeStep: Info,
  screenTransitionDirection: #Forward,
  serviceUrl: defaultService,
  serviceDescription: None,
  userDomain: "",
  dateOfBirth: None,
  email: "",
  password: "",
  inviteCode: "",
  handle: "",
  error: "",
  errorField: None,
  isLoading: false,
  pendingSubmit: Null.null,
  signupStartTime: Date.now(),
  fieldErrors: dict{
    "invite-code": 0.0,
    "email": 0.0,
    "handle": 0.0,
    "password": 0.0,
    "date-of-birth": 0.0,
  },
  backgroundCount: 0.0,
}

let is13 = date => getAge(date) >= 13.0
let is18 = date => getAge(date) >= 18.0

let transition = (state: state, activeStep, screenTransitionDirection) => {
  ...state,
  activeStep,
  screenTransitionDirection,
  hasPrev: activeStep !== Info,
  error: "",
  errorField: None,
}

let reducer = (state: state, action: action) => {
  let hasPrev = state.activeStep !== Info
  let next = switch action {
  | SetAnalytics({value}) => {...state, analytics: Some(value), hasPrev}
  | Prev(_) =>
    switch state.activeStep {
    | Info => {...state, hasPrev}
    | Handle => transition(state, Info, #Backward)
    | Captcha => transition(state, Handle, #Backward)
    }
  | Next(_) =>
    switch state.activeStep {
    | Captcha => {...state, hasPrev}
    | Info => transition(state, Handle, #Forward)
    | Handle => transition(state, Captcha, #Forward)
    }
  | SetStep({value}) => {...state, activeStep: value, hasPrev: value !== Info}
  | SetServiceUrl({value}) => {...state, serviceUrl: value, hasPrev}
  | SetServiceDescription({value}) =>
    NativeApi.LayoutAnimation.configureNext(NativeApi.LayoutAnimation.easeInEaseOut)
    {
      ...state,
      serviceDescription: value,
      userDomain: value->Option.flatMap(info => info.availableUserDomains[0])->Option.getOr(""),
      isLoading: false,
      hasPrev,
    }
  | SetEmail({value}) => {...state, email: value, hasPrev}
  | SetPassword({value}) => {...state, password: value, hasPrev}
  | SetDateOfBirth({value}) => {...state, dateOfBirth: value, hasPrev}
  | SetInviteCode({value}) => {...state, inviteCode: value, hasPrev}
  | SetHandle({value}) => {...state, handle: value, hasPrev}
  | SetIsLoading({value}) => {...state, isLoading: value, hasPrev}
  | SetError({value, ?field}) =>
    // The original reducer shares the metrics accumulator
    // between snapshots; submitted state can already be held by its effect.
    field->Option.forEach(field => {
      let key = (field :> string)
      let count =
        Dict.get(state.fieldErrors, key)->Option.filter(JsValue.isTruthy)->Option.getOr(0.0) + 1.0
      Dict.set(state.fieldErrors, key, count)
      state.analytics->Option.forEach(analytics =>
        PostUi.metric(
          analytics,
          "signup:fieldError",
          dict{
            "field": JsValue.toUnknown(field),
            "errorCount": JsValue.toUnknown(count),
            "errorMessage": JsValue.toUnknown(value),
            "activeStep": JsValue.toUnknown(state.activeStep),
          },
        )
      )
    })
    {...state, error: value, errorField: field, hasPrev}
  | ClearError(_) => {...state, error: "", errorField: None, hasPrev}
  | Submit({task}) => {...state, pendingSubmit: Null.make(task), hasPrev}
  | IncrementBackgroundCount(_) =>
    let backgroundCount = state.backgroundCount + 1.0
    state.analytics->Option.forEach(analytics =>
      PostUi.metric(
        analytics,
        "signup:backgrounded",
        dict{
          "activeStep": JsValue.toUnknown(state.activeStep),
          "backgroundCount": JsValue.toUnknown(backgroundCount),
        },
      )
    )
    {...state, backgroundCount, hasPrev}
  | Finish(_) => {...state, hasPrev}
  }
  state.analytics->Option.forEach(analytics => {
    PostUi.logger(analytics)->debugState("signup", next)
    if state.activeStep !== next.activeStep {
      PostUi.logger(analytics)->debugStep("signup: step changed", {"activeStep": next.activeStep})
    }
  })
  next
}

type context = {state: state, dispatch: action => unit}
let signupContext = React.createContext(None)
@set external setDisplayName: (React.Context.t<option<context>>, string) => unit = "displayName"
signupContext->setDisplayName("SignupContext")

let useSignupContext = () =>
  switch React.useContext(signupContext) {
  | Some(context) => context
  | None => JsExn.throw(JsError.make("Signup context requires its provider"))
  }

let \"SignupContext" = signupContext

// Session API is app-shaped, not the lexicon request (birthDate is a Date).
type accountProps = {
  service: string,
  email: string,
  handle: string,
  password: string,
  birthDate: Date.t,
  inviteCode: string,
  verificationCode: option<string>,
}

type createMetrics = {signupDuration: float, fieldErrorsTotal: float, backgroundCount: float}
type sessionApi = {createAccount: (accountProps, createMetrics) => promise<unit>}
@module("#/state/session") external useSessionApi: unit => sessionApi = "useSessionApi"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external createAccountMethod: RescriptAtproto.Client.method<
  RescriptAtproto.Server.createAccountInput,
  RescriptAtproto.Server.createAccountOutput,
> = "createAccount"

@module("#/lib/strings/errors") external cleanError: JsPromise.reason => string = "cleanError"
let matchError = reason => AgeAssuranceApiUi.matchXrpcError(reason, createAccountMethod)

let classifyExpectedSignupError = reason =>
  switch matchError(reason) {
  | Some(
      "InvalidHandle" | "HandleNotAvailable" | "InvalidPassword" | "UnsupportedDomain",
    ) as code => code
  | _ =>
    if String.includes(JsPromise.stringify(reason), "Email already taken") {
      Some("EmailTaken")
    } else if NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
      Some("NetworkError")
    } else {
      None
    }
  }

let verificationCode = state =>
  state.pendingSubmit->Null.toOption->Option.flatMap(task => task.verificationCode)

let useSubmitSignup = () => {
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let {createAccount} = useSessionApi()
  let onboardingDispatch = SettingsRootUi.useOnboardingDispatch()
  React.useMemo4(() => {
    let run = NativeControl.createSelectedAwaitGuardAfter((
      (state, dispatch): (state, action => unit),
    ) => {
      let error = (step, field, value) => {
        dispatch(SetStep({value: step}))
        dispatch(SetError({value, field}))
        None
      }
      if state.email === "" {
        error(Info, #email, l(Lingui.msgTag`Please enter your email.`))
      } else if !EmailValidator.validate(state.email) {
        error(Info, #email, l(Lingui.msgTag`Your email appears to be invalid.`))
      } else if state.password === "" {
        error(Info, #password, l(Lingui.msgTag`Please choose your password.`))
      } else if state.handle === "" {
        error(Handle, #handle, l(Lingui.msgTag`Please choose your handle.`))
      } else {
        switch state.dateOfBirth {
        | None => error(Info, #"date-of-birth", l(Lingui.msgTag`Please enter your date of birth.`))
        | Some(dateOfBirth) =>
          if (
            state.serviceDescription
            ->Option.map(info => info.phoneVerificationRequired === Some(true))
            ->Option.getOr(false) && !JsValue.isTruthy(verificationCode(state))
          ) {
            dispatch(SetStep({value: Captcha}))
            PostUi.loggerErrorRaw(
              PostUi.logger(ax),
              "Signup: captcha code missing at submit",
              dict{},
            )->ignore
            dispatch(SetError({value: l(Lingui.msgTag`Please complete the verification captcha.`)}))
            None
          } else {
            dispatch(SetError({value: ""}))
            dispatch(SetIsLoading({value: true}))
            let verificationCode = verificationCode(state)
            Some(
              (
                {
                  start: () =>
                    createAccount(
                      {
                        service: state.serviceUrl,
                        email: state.email,
                        handle: Handles.createFullHandle(state.handle, state.userDomain),
                        password: state.password,
                        birthDate: dateOfBirth,
                        inviteCode: String.trim(state.inviteCode),
                        verificationCode,
                      },
                      {
                        signupDuration: Date.now() - state.signupStartTime,
                        fieldErrorsTotal: Array.reduce(
                          JsObject.values(state.fieldErrors),
                          0.0,
                          (a, b) => a + b,
                        ),
                        backgroundCount: state.backgroundCount,
                      },
                    ),
                  onSuccess: () => onboardingDispatch({kind: #start}),
                  onFailure: reason => {
                    if matchError(reason) === Some("InvalidInviteCode") {
                      dispatch(
                        SetError({
                          value: l(
                            Lingui.msgTag`Invite code not accepted. Check that you input it correctly and try again.`,
                          ),
                          field: #"invite-code",
                        }),
                      )
                      dispatch(SetStep({value: Info}))
                    } else {
                      let error = cleanError(reason)
                      let isHandleError = String.includes(String.toLowerCase(error), "handle")
                      dispatch(SetIsLoading({value: false}))
                      dispatch(
                        SetError({value: error, field: ?{isHandleError ? Some(#handle) : None}}),
                      )
                      dispatch(SetStep({value: isHandleError ? Handle : Info}))
                      switch classifyExpectedSignupError(reason) {
                      | Some(expected) =>
                        PostUi.metric(
                          ax,
                          "signup:createAccountFailure",
                          dict{"reason": JsValue.toUnknown(expected)},
                        )
                      | None =>
                        PostUi.loggerErrorRaw(
                          PostUi.logger(ax),
                          "Signup: unexpected createAccount failure",
                          dict{"safeMessage": JsValue.toUnknown(reason)},
                        )->ignore
                      }
                    }
                  },
                  after: () => dispatch(SetIsLoading({value: false})),
                }: NativeControl.awaitSelectionAfter<unit>
              ),
            )
          }
        }
      }
    })
    (state, dispatch) => run((state, dispatch))
  }, (l, ax, createAccount, onboardingDispatch))
}
