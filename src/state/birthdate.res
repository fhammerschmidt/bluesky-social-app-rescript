module Client = RescriptAtproto.Client

// 3.6s in dev (the original 0.001h), 48h in production.
let birthdateDelayHours = AppEnv.isDev ? 0.001 : 48.

let snoozeBirthdateUpdateAllowedForDid = did =>
  Storage.Account.set(
    did,
    StorageKeys.Account.birthdateLastUpdatedAt,
    Date.make()->Date.toISOString,
  )

let hasSnoozedBirthdateUpdateForDid = did =>
  Storage.Account.get(did, StorageKeys.Account.birthdateLastUpdatedAt)->JsValue.isTruthy

let useIsBirthdateUpdateAllowed = () => {
  let {currentAccount} = SessionContexts.useSession()
  React.useMemo1(() =>
    switch currentAccount {
    | None => false
    | Some({did}) =>
      switch Storage.Account.get(did, StorageKeys.Account.birthdateLastUpdatedAt) {
      | Some(lastUpdated) if lastUpdated !== "" =>
        let diffMs = Date.now() - Date.getTime(Date.fromString(lastUpdated))
        diffMs / (1000. * 60. * 60.) >= birthdateDelayHours
      | _ => true
      }
    }
  , [currentAccount])
}

type variables = {birthDate: Date.t}

let useBirthdateMutation = () => {
  let queryClient = ReactQuery.useQueryClient()
  let {currentAccount} = SessionContexts.useSession()
  let pdsClient = SessionContexts.usePdsClient()
  let patchOtherRequiredData = Data.usePatchOtherRequiredData()
  ReactQuery.useMutationWithVariables({
    mutationFn: async ({birthDate}: variables) => {
      let bday = Date.toISOString(birthDate)
      let _ = await Client.call(
        pdsClient,
        BskyPreferences.setPersonalDetails,
        {birthDate: birthDate},
      )
      await ReactQuery.invalidateQueries(
        queryClient,
        {queryKey: PreferenceQueries.preferencesQueryKey},
      )
      if AgeAssuranceUtil.isUnderAge(Date.toISOString(birthDate), 18.) {
        await RestrictChatSettings.restrictChatSettings({
          client: pdsClient,
          restrictIncoming: true,
          restrictGroupInvites: true,
        })
      }
      patchOtherRequiredData({birthdate: Some(bday)})
      switch currentAccount {
      | Some({did}) => snoozeBirthdateUpdateAllowedForDid(did)
      | None => ()
      }
    },
  })
}
