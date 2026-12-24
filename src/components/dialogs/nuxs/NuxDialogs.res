type queued = {id: string, enabled: NuxDialogUi.enabledProps => bool}

let queuedNuxs = [
  {id: NuxQueueUi.editNux, enabled: EditPostsAnnouncement.enabled},
  {id: NuxQueueUi.groupNux, enabled: GroupChatsAnnouncement.enabled},
  {id: NuxDialogUi.inviteNux, enabled: InviteFriendsAnnouncement.enabled},
]

let context = React.createContext({NuxDialogUi.activeNux: None, dismissActiveNux: () => ()})
Bindings.ReactState.setContextDisplayName(context, "NuxDialogContext")
let useNuxDialogContext = () => React.useContext(context)

type innerProps = {
  currentAccount: BadgeUi.account,
  currentProfile: NuxDialogUi.profile,
  preferences: NuxDialogUi.preferences,
}

module Inner = {
  let make = React.component(({currentAccount, currentProfile, preferences}: innerProps) => {
    let ax = PostUi.useAnalytics()
    let geolocation = NuxQueueUi.useGeolocation()
    let {nuxs} = NuxQueueUi.useNuxs()
    let (snoozed, setSnoozed) = Bindings.ReactState.useLazyBoolState(Snoozing.isSnoozed)
    let (activeNux, setActiveNux) = Bindings.ReactState.useEmptyStringState()
    let {mutateAsync: saveNux} = NuxQueueUi.useSaveNux()
    let {mutate: resetNuxs} = NuxQueueUi.useResetNuxs()
    let snoozeNuxDialog = React.useCallback1(() => {
      Snoozing.snooze()
      setSnoozed(true)
    }, [setSnoozed])
    let dismissActiveNux = React.useCallback2(() => {
      switch activeNux {
      | Some(id) if id != "" => setActiveNux(None)
      | _ => ()
      }
    }, (activeNux, setActiveNux))
    React.useEffect1(() => {
      if NuxQueueUi.isDev && typeof(NuxQueueUi.window) != #undefined {
        NuxQueueUi.setClearNuxDialog(
          NuxQueueUi.window,
          id =>
            switch id {
            | Nullable.Value(id) if Bindings.JsValue.isTruthy(id) =>
              resetNuxs([id])
              Snoozing.unsnooze()
            | _ => ()
            },
        )
      }
      None
    }, [resetNuxs])
    React.useEffect(() => {
      if !snoozed {
        switch nuxs {
        | Nullable.Value(nuxs) =>
          let winner = queuedNuxs->Array.find(
            ({id, enabled}) => {
              let completed = switch nuxs->Array.find(nux => nux.id === id) {
              | Some(nux) => nux.completed
              | None => false
              }
              !completed &&
              enabled({
                features: NuxQueueUi.features(ax),
                currentAccount,
                currentProfile,
                preferences,
                geolocation,
              })
            },
          )
          switch winner {
          | Some({id}) =>
            NuxQueueUi.debug(`NUX dialogs: activating '${id}' NUX`)
            setActiveNux(Some(id))
            snoozeNuxDialog()
            saveNux({id, completed: true, data: None})
            ->Bindings.JsPromise.catchRaw(
              e =>
                NuxQueueUi.error(
                  `NUX dialogs: failed to upsert '${id}' NUX`,
                  {safeMessage: Bindings.JsPromise.rawMessage(e)},
                ),
            )
            ->ignore
          | None => ()
          }
        | _ => ()
        }
      }
      None
    }, (
      NuxQueueUi.features(ax),
      nuxs,
      snoozed,
      snoozeNuxDialog,
      saveNux,
      currentAccount,
      currentProfile,
      preferences,
      geolocation,
    ))
    let ctx = React.useMemo2(
      (): NuxDialogUi.context => {activeNux, dismissActiveNux},
      (activeNux, dismissActiveNux),
    )
    React.jsxs(
      React.Context.provider(context),
      {
        value: ctx,
        children: React.array([
          activeNux === Some(NuxQueueUi.editNux)
            ? <EditPostsAnnouncement />
            : Bindings.ReactElements.falseNode,
          activeNux === Some(NuxQueueUi.groupNux)
            ? <GroupChatsAnnouncement />
            : Bindings.ReactElements.falseNode,
          // Always keep invite-friends control mounted across its handoff.
          <InviteFriendsAnnouncement />,
        ]),
      },
    )
  })
}

let \"NuxDialogs" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let {currentAccount} = NuxQueueUi.useSession()
  let {data: preferences} = NuxQueueUi.usePreferencesQuery()
  let {data: profile} = NuxQueueUi.useProfileQuery({
    did: currentAccount->Nullable.toOption->Option.map(account => account.did),
    staleTime: NuxQueueUi.staleInfinity,
  })
  let onboardingActive = NuxQueueUi.useOnboardingState().isActive
  if onboardingActive {
    React.null
  } else {
    switch (currentAccount, preferences, profile) {
    | (Nullable.Value(currentAccount), Nullable.Value(preferences), Nullable.Value(currentProfile))
      if Bindings.JsValue.isTruthy(currentProfile.createdAt) &&
      currentProfile.createdAt !== Nullable.make("0001-01-01T00:00:00.000Z") =>
      <Inner currentAccount currentProfile preferences />
    | _ => React.null
    }
  }
})
