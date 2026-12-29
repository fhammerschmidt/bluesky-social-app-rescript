type registrationRequest = {token: ExpoNotifications.devicePushToken, isAgeRestricted: bool}
type getAndRegisterOptions = {isAgeRestricted?: bool}
type context = [#StartOnboarding | #AfterOnboarding | #Login | #Home]
let useRegisterPushToken: unit => registrationRequest => option<promise<unit>>

let useGetAndRegisterPushToken: unit => option<getAndRegisterOptions> => promise<
  option<ExpoNotifications.devicePushToken>,
>

let useNotificationsRegistration: unit => unit
let useRequestNotificationsPermission: unit => context => promise<unit>
let decrementBadgeCount: float => promise<unit>
let resetBadgeCount: unit => promise<unit>
let unregisterPushToken: array<SessionUtil.temporaryClient> => promise<unit>
