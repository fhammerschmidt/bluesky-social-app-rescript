let maxExpiryRescueGenerations = 5
let \"MAX_EXPIRY_RESCUE_GENERATIONS" = maxExpiryRescueGenerations

type options = {
  dyingRefreshJwt: string,
  candidates: array<option<SessionAccount.t>>,
  failedRefreshJwts: Set.t<string>,
}

let pickExpiryRescueCandidate = ({dyingRefreshJwt, candidates, failedRefreshJwts}: options) =>
  if failedRefreshJwts->Set.size >= maxExpiryRescueGenerations {
    None
  } else {
    let selected = ref(None)
    for candidate of Array.asIterable(candidates) {
      switch candidate {
      | Some(account) =>
        switch account.refreshJwt {
        | Some(token)
          if token !== "" && token !== dyingRefreshJwt && !(failedRefreshJwts->Set.has(token)) =>
          selected := Some(account)
          break
        | _ => ()
        }
      | None => ()
      }
    }
    selected.contents
  }
