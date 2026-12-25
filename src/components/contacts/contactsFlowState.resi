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

let useFindContactsFlowState: option<state> => (state, action => unit)
let \"FindContactsGoBackContext": React.Context.t<option<unit => unit>>
let useOnPressBackButton: unit => option<RescriptUi.gestureEvent => unit>
