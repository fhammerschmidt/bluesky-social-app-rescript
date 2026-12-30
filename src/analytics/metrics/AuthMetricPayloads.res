type nextPressed = {activeStep: SignupStep.t, phoneVerificationRequired?: bool}
type backPressed = {activeStep: SignupStep.t}

type captchaFailure = {
  reason: [#"state-mismatch" | #"webview-error" | #"http-error"],
  host?: string,
  statusCode?: float,
}

type captchaBlockedLoad = {host: string, isTopFrame: bool}
type captchaBackPress = {phase?: [#attesting | #challenge]}
type createAccountFailure = {reason: string}
type fieldError = {field: string, errorCount: float, errorMessage: string, activeStep: SignupStep.t}
type backgrounded = {activeStep: SignupStep.t, backgroundCount: float}
type handleAvailability = {typeahead?: bool}
type handleSuggestionSelected = {method: string}
type hostingProviderPressed = {hostingProviderDidChange: bool}

type signinSuccess = {
  isUsingCustomProvider: bool,
  timeTakenSeconds: float,
  failedAttemptsCount: float,
}

type signinBackPressed = {failedAttemptsCount: float}
