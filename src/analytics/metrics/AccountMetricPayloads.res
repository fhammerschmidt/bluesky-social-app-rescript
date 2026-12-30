type loginContext = [#LoginForm | #SwitchAccount | #ChooseAccountForm | #Settings | #Notification]

type logoutContext = [
  | #SwitchAccount
  | #Settings
  | #SignupQueued
  | #Deactivated
  | #Takendown
  | #AgeAssuranceDataUnavailableScreen
  | #AgeAssuranceNoAccessScreen
]

type signupMetrics = {signupDuration: float, fieldErrorsTotal: float, backgroundCount: float}
type loggedIn = {logContext: loginContext, withPassword: bool}
type loggedOut = {logContext: logoutContext, scope: [#current | #every]}
