// End-to-end tests deliberately avoid native push permissions, registration,
// unregistration and badge side effects. Metro selects this variant only when
// the existing E2E source-extension override is enabled.
type registrationRequest = {token: ExpoNotifications.devicePushToken, isAgeRestricted: bool}
type getAndRegisterOptions = {isAgeRestricted?: bool}
type context = [#StartOnboarding | #AfterOnboarding | #Login | #Home]

let useRegisterPushToken = () => (_: registrationRequest) => None
let useNotificationsRegistration = () => ()
let useRequestNotificationsPermission = () => async (_: context) => ()

let useGetAndRegisterPushToken = () =>
  React.useCallback0(async (_: option<getAndRegisterOptions>) => None)

let decrementBadgeCount = async (_by: float) => ()
let resetBadgeCount = async () => ()
let unregisterPushToken = async (_clients: array<SessionUtil.temporaryClient>) => ()
