type countryCode = InternationalTelephoneCodes.countryCode
type contact = Bindings.ExpoContacts.contact
type matched = {profile: Bindings.ProfileModeration.view, contact: option<contact>}

@tag("step")
type state =
  | @as("1: phone input") PhoneInput({phoneNumber?: string, phoneCountryCode?: countryCode})
  | @as("2: verify number")
  VerifyNumber({
      phoneCountryCode: countryCode,
      phoneNumber: string,
      lastSentAt: Null.t<Date.t>,
    })
  | @as("3: get contacts")
  GetContacts({
      token: string,
      phoneCountryCode: countryCode,
      phoneNumber: string,
      contacts?: array<contact>,
    })
  | @as("4: view matches")
  ViewMatches({
      contacts: array<contact>,
      matches: array<matched>,
      // Keep dismissed matches separate to support rolling back optimistic updates.
      dismissedMatches: array<string>,
    })

type phoneInput = {phoneCountryCode: countryCode, phoneNumber: string}
type verified = {token: string}
type contacts = {contacts: array<contact>}
type synced = {matches: array<matched>, contacts: array<contact>}
type dismissed = {did: string}

@tag("type")
type action =
  | @as("SUBMIT_PHONE_NUMBER") Submit({payload: phoneInput})
  | @as("RESEND_VERIFICATION_CODE") Resend({})
  | @as("VERIFY_PHONE_NUMBER_SUCCESS") VerifySuccess({payload: verified})
  | @as("GET_CONTACTS_SUCCESS") GetContactsSuccess({payload: contacts})
  | @as("SYNC_CONTACTS_SUCCESS") SyncSuccess({payload: synced})
  | @as("BACK") Back({})
  | @as("DISMISS_MATCH") Dismiss({payload: dismissed})
  | @as("DISMISS_MATCH_FAILED") DismissFailed({payload: dismissed})

@get external step: state => string = "step"
@get @return(nullable) external phoneCountryCode: state => option<countryCode> = "phoneCountryCode"
@get @return(nullable) external phoneNumber: state => option<string> = "phoneNumber"
@get external lastSentAt: state => Nullable.t<Date.t> = "lastSentAt"
@get @return(nullable) external token: state => option<string> = "token"

type transitionError

@module("./InvalidStateTransitionError") @new
external transitionError: string => transitionError = "InvalidStateTransitionError"

let invalidTransition = (state, expected) =>
  Bindings.NativeControl.raiseReason(
    transitionError("Invalid state transition: expecting " ++ expected ++ ", got " ++ step(state)),
  )

module OpenState: {
  let submit: action => state
  let resend: state => state
  let verify: (state, action) => state
  let back: state => state
  let getContacts: (state, action) => state
  let sync: action => state
  let dismiss: (state, action) => state
  let dismissFailed: (state, action) => state
} = {
  // These projections are used only after the reducer has checked both tags.
  // Keep the original open object spread and property evaluation order.
  external view: 'a => dict<unknown> = "%identity"
  external asState: dict<unknown> => state = "%identity"
  @get external phonePayload: action => phoneInput = "payload"
  @get external verifiedPayload: action => verified = "payload"
  @get external contactsPayload: action => contacts = "payload"
  @get external syncedPayload: action => synced = "payload"
  @get external dismissedPayload: action => dismissed = "payload"
  @get external phoneCountryCode: state => countryCode = "phoneCountryCode"
  @get external phoneNumber: state => string = "phoneNumber"
  @get external dismissedMatches: state => array<string> = "dismissedMatches"

  let submit = action =>
    asState(
      dict{
        "step": Bindings.JsValue.toUnknown("2: verify number"),
        ...view(phonePayload(action)),
        "lastSentAt": Bindings.JsValue.toUnknown(Null.null),
      },
    )

  let resend = state =>
    asState(dict{...view(state), "lastSentAt": Bindings.JsValue.toUnknown(Date.make())})

  let verify = (state, action) => GetContacts({
    token: verifiedPayload(action).token,
    phoneCountryCode: phoneCountryCode(state),
    phoneNumber: phoneNumber(state),
  })

  let back = state => PhoneInput({
    phoneNumber: phoneNumber(state),
    phoneCountryCode: phoneCountryCode(state),
  })

  let getContacts = (state, action) =>
    asState(
      dict{
        ...view(state),
        "contacts": Bindings.JsValue.toUnknown(contactsPayload(action).contacts),
      },
    )

  let sync = action => ViewMatches({
    contacts: syncedPayload(action).contacts,
    matches: syncedPayload(action).matches,
    dismissedMatches: [],
  })

  let dismiss = (state, action) =>
    asState(
      dict{
        ...view(state),
        "dismissedMatches": Bindings.JsValue.toUnknown(
          Array.concat(
            dismissedMatches(state)->Set.fromArray->Set.toArray,
            [dismissedPayload(action).did],
          ),
        ),
      },
    )

  let dismissFailed = (state, action) =>
    asState(
      dict{
        ...view(state),
        "dismissedMatches": Bindings.JsValue.toUnknown(
          dismissedMatches(state)->Array.filter(did => did != dismissedPayload(action).did),
        ),
      },
    )
}

let reducer = (state, action) =>
  switch action {
  | Submit(_) =>
    switch state {
    | PhoneInput(_) => OpenState.submit(action)
    | _ => invalidTransition(state, "1: phone input")
    }
  | Resend(_) =>
    switch state {
    | VerifyNumber(_) => OpenState.resend(state)
    | _ => invalidTransition(state, "2: verify number")
    }
  | VerifySuccess(_) =>
    switch state {
    | VerifyNumber(_) => OpenState.verify(state, action)
    | _ => invalidTransition(state, "2: verify number")
    }
  | Back(_) =>
    switch state {
    | VerifyNumber(_) => OpenState.back(state)
    | _ => invalidTransition(state, "2: verify number")
    }
  | GetContactsSuccess(_) =>
    switch state {
    | GetContacts(_) => OpenState.getContacts(state, action)
    | _ => invalidTransition(state, "3: get contacts")
    }
  | SyncSuccess(_) =>
    switch state {
    | GetContacts(_) => OpenState.sync(action)
    | _ => invalidTransition(state, "3: get contacts")
    }
  | Dismiss(_) =>
    switch state {
    | ViewMatches(_) => OpenState.dismiss(state, action)
    | _ => invalidTransition(state, "4: view matches")
    }
  | DismissFailed(_) =>
    switch state {
    | ViewMatches(_) => OpenState.dismissFailed(state, action)
    | _ => invalidTransition(state, "4: view matches")
    }
  }

let useFindContactsFlowState = initialState =>
  React.useReducer(reducer, initialState->Option.getOr(PhoneInput({})))

let \"FindContactsGoBackContext" = React.createContext(None)

let useOnPressBackButton = () =>
  switch React.useContext(\"FindContactsGoBackContext") {
  | Some(goBack) if Bindings.JsValue.isTruthy(goBack) =>
    Some(
      evt => {
        evt->BadgeUi.preventDefault
        goBack()
      },
    )
  | _ => None
  }
