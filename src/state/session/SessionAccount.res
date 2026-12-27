// The persisted account record is owned by the session provider. Keep its raw
// identity when passing it back to the session API.
type t = {
  service: string,
  did: string,
  handle: string,
  email?: string,
  emailConfirmed?: bool,
  emailAuthFactor?: bool,
  refreshJwt?: string,
  accessJwt?: string,
  signupQueued?: bool,
  active?: bool,
  status?: string,
  pdsUrl?: string,
  isSelfHosted?: bool,
}

type session = {accounts: array<t>, currentAccount: option<t>, hasSession: bool}
@module("#/state/session") external useSession: unit => session = "useSession"
type resumeApi = {resumeSession: (t, bool) => promise<unit>}
@module("#/state/session") external useResumeApi: unit => resumeApi = "useSessionApi"
