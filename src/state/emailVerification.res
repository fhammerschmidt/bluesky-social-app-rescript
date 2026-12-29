@module("#/state/queries") @scope("STALE") external infinity: float = "INFINITY"

type state = {needsEmailVerification: bool}
let context: React.Context.t<option<state>> = React.createContext(None)
ReactState.setContextDisplayName(context, "EmailVerificationContext")

module ContextProvider = {
  let make = React.Context.provider(context)
}

type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => {
  let {currentAccount} = SessionAccount.useSession()
  let profile = ProfileQueries.useProfileQuery({
    did: currentAccount->Option.map(account => account.PersistedSchema.did),
    staleTime: infinity,
  })->ReactQuery.fullData
  let checkEmailConfirmed = ServiceConfigProvider.useCheckEmailConfirmed()
  // Accounts created from 11 AM PST on November 18, 2024.
  let isNewEnough = switch profile->Option.flatMap(profile =>
    profile->ProfileModeration.createdAt->Nullable.toOption
  ) {
  | Some(createdAt) if createdAt !== "" =>
    JsDate.parse(createdAt) >= JsDate.parse("2024-11-18T19:00:00.000Z")
  | _ => false
  }
  let isSelfHost = switch currentAccount {
  | Some(account) =>
    UrlHelpers.getHostnameFromUrl(Url.String(account.service)) !==
      UrlHelpers.getHostnameFromUrl(Url.String(UrlHelpers.bskyService))
  | None => false
  }
  let emailConfirmed =
    currentAccount->Option.flatMap(account => account.emailConfirmed)->Option.getOr(false)
  let needsEmailVerification = !isSelfHost && checkEmailConfirmed && !emailConfirmed && isNewEnough
  let value = React.useMemo1(
    () => {needsEmailVerification: needsEmailVerification},
    [needsEmailVerification],
  )
  <ContextProvider value={Some(value)}>{children}</ContextProvider>
}

ReactState.setComponentDisplayName(make, "EmailVerificationProvider")
let \"Provider" = make

let useEmail = () =>
  switch React.useContext(context) {
  | Some(ctx) => ctx
  | None => JsExn.throw(JsError.make("useEmail must be used within a EmailVerificationProvider"))
  }
