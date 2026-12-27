let \"MAX_EXPIRY_RESCUE_GENERATIONS": int

type options = {
  dyingRefreshJwt: string,
  candidates: array<option<SessionAccount.t>>,
  failedRefreshJwts: Set.t<string>,
}

let pickExpiryRescueCandidate: options => option<SessionAccount.t>
