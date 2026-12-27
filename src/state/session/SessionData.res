@module("#/lib/constants") external bskyService: string = "BSKY_SERVICE"
@module("#/lib/type-guards") external hasProp: (unknown, string) => bool = "hasProp"

// Whether this access token was issued for a queued signup.
let isSignupQueued = (accessJwt: option<string>) =>
  switch accessJwt {
  | Some(token) if token !== "" =>
    let data = JwtDecode.decode(token)
    hasProp(data, "scope") &&
    JwtDecode.scope(data) === JsValue.toUnknown("com.atproto.signupQueued")
  | _ => false
  }

// Explicit serialization order is load-bearing for the reducer fast path.
let sessionDataToSessionAccount = (
  session: Nullable.t<RescriptAtproto.PasswordSession.data>,
  service,
  storedPdsUrl,
) =>
  switch session->Nullable.toOption {
  | None => None
  | Some(session) =>
    let normalizedService = Url.make(service)->Url.toString
    let pdsUrl = switch RescriptAtproto.PasswordSession.extractPdsEndpoint(session.didDoc) {
    | Some(url) => Some(url)
    | None => storedPdsUrl
    }
    let account: SessionAccount.t = {
      service: normalizedService,
      did: session.did,
      handle: session.handle,
      email: ?session.email,
      emailConfirmed: session.emailConfirmed === Some(true),
      emailAuthFactor: session.emailAuthFactor === Some(true),
      refreshJwt: session.refreshJwt,
      accessJwt: session.accessJwt,
      signupQueued: isSignupQueued(Some(session.accessJwt)),
      active: ?session.active,
      status: ?session.status,
      pdsUrl: ?switch pdsUrl {
      | Some(url) if url !== "" => Some(Url.make(url)->Url.toString)
      | _ => None
      },
      isSelfHosted: !(normalizedService->String.startsWith(bskyService)),
    }
    Some(account)
  }

let sessionAccountToSessionData = (
  account: SessionAccount.t,
): RescriptAtproto.PasswordSession.data => {
  accessJwt: account.accessJwt->Option.getOr(""),
  active: account.active->Option.getOr(true),
  did: account.did,
  email: ?account.email,
  emailAuthFactor: ?account.emailAuthFactor,
  emailConfirmed: ?account.emailConfirmed,
  handle: account.handle,
  refreshJwt: account.refreshJwt->Option.getOr(""),
  status: ?account.status,
  service: account.service,
}

let isSessionExpired = (account: SessionAccount.t) =>
  switch account.accessJwt {
  | Some(token) if token !== "" => Jwt.isJwtExpired(token)
  | _ => true
  }
