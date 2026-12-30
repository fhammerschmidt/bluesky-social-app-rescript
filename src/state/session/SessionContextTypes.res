type signupMetrics = AccountMetricPayloads.signupMetrics
type loginContext = AccountMetricPayloads.loginContext
type logoutContext = AccountMetricPayloads.logoutContext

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
