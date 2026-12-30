let useCurrentAccountProfile = () => {
  let {currentAccount} = SessionAccount.useSession()
  let profile = ProfileQueries.useProfileQuery({
    did: currentAccount->Option.map(account => account.did),
  })->ReactQuery.fullDataObserved
  ProfileShadow.useMaybeProfileShadow(profile)->Nullable.toOption
}
