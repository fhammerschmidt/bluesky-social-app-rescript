type accountStorage
@module("#/storage") external account: accountStorage = "account"
@send external get: (accountStorage, (string, [#isBetaUser])) => option<bool> = "get"
@send external set: (accountStorage, (string, [#isBetaUser]), bool) => unit = "set"
type props = {}

@react.componentWithProps
let make = (_: props) => {
  let {currentAccount} = SessionAccount.useSession()
  let did = currentAccount->Option.map(account => account.did)
  let {data} = BetaPreferences.usePreferencesQuery()
  let isBetaUser =
    data
    ->Nullable.toOption
    ->Option.flatMap(prefs => prefs.bskyAppState->Nullable.toOption)
    ->Option.flatMap(state => state.isBetaUser->Nullable.toOption)
  React.useEffect2(() => {
    switch (did, isBetaUser) {
    | (Some(did), Some(value)) if did !== "" && get(account, (did, #isBetaUser)) !== Some(value) =>
      set(account, (did, #isBetaUser), value)
    | _ => ()
    }
    None
  }, (did, isBetaUser))
  React.null
}

let \"BetaUserStorageSync" = make
