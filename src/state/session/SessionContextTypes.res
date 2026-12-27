type signupMetrics = {
  signupDuration: float,
  fieldErrorsTotal: float,
  backgroundCount: float,
}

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

type api = {
  createAccount: (CreateAccount.input, signupMetrics) => promise<unit>,
  login: (SessionCore.loginInput, loginContext) => promise<unit>,
  logoutCurrentAccount: logoutContext => unit,
  logoutEveryAccount: logoutContext => unit,
  resumeSession: (SessionAccount.t, option<bool>) => promise<unit>,
  removeAccount: SessionAccount.t => unit,
  // Patch email fields without rotating tokens or rebuilding the session.
  partialRefreshSession: unit => promise<unit>,
  // Resolve only after token rotation, with the fresh account rather than the
  // possibly stale React render snapshot; resolve None when logged out.
  refreshSession: unit => promise<option<SessionAccount.t>>,
}
