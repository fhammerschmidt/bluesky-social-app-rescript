type input = {
  service: string,
  email: string,
  password: string,
  handle: string,
  birthDate: Date.t,
  inviteCode?: string,
  verificationPhone?: string,
  verificationCode?: string,
}

let createSessionBundleAndCreateAccount: (
  input,
  SessionCore.onSessionChange,
) => promise<SessionCore.snapshot>
