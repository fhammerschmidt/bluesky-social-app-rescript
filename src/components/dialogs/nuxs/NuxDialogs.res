type queued = {id: string, enabled: NuxDialogUi.enabledProps => bool}

let queuedNuxs = [
  {id: NuxQueueUi.editNux, enabled: EditPostsAnnouncement.enabled},
  {id: NuxQueueUi.groupNux, enabled: GroupChatsAnnouncement.enabled},
  {id: NuxDialogUi.inviteNux, enabled: InviteFriendsAnnouncement.enabled},
]

let context = React.createContext({NuxDialogUi.activeNux: None, dismissActiveNux: () => ()})
ReactState.setContextDisplayName(context, "NuxDialogContext")
let useNuxDialogContext = () => React.useContext(context)

type innerProps = {
  currentAccount: BadgeUi.account,
  currentProfile: NuxDialogUi.profile,
  preferences: NuxDialogUi.preferences,
}

module Inner = {
  type props = innerProps

  @react.componentWithProps
  let make = ({currentAccount, currentProfile, preferences}: props) => {
    let ax = PostUi.useAnalytics()
    let geolocation = NuxQueueUi.useGeolocation()
    let nuxs = switch NuxQueries.useNuxs() {
    | NuxQueries.Ready({nuxs}) => Some(nuxs)
    | Error(_) | Loading(_) => None
    }
    let (snoozed, setSnoozed) = ReactState.useLazyBoolState(Snoozing.isSnoozed)
    let (activeNux, setActiveNux) = ReactState.useEmptyStringState()
    let {mutateAsync: saveNux} = NuxQueries.useSaveNux()
    let {mutate: resetNuxs} = NuxQueries.useResetNuxs()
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
        NuxQueueUi.setClearNuxDialog(NuxQueueUi.window, id =>
          switch id {
          | Nullable.Value(id) if JsValue.isTruthy(id) =>
            resetNuxs([id])
            Snoozing.unsnooze()
          | _ => ()
          }
        )
      }
      None
    }, [resetNuxs])
    React.useEffect(() => {
      if !snoozed {
        switch nuxs {
        | Some(nuxs) =>
          let winner = queuedNuxs->Array.find(({id, enabled}) => {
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
          })
          switch winner {
          | Some({id}) =>
            NuxQueueUi.debug(`NUX dialogs: activating '${id}' NUX`)
            setActiveNux(Some(id))
            snoozeNuxDialog()
            saveNux({id, completed: true, data: None})
            ->JsPromise.catchRaw(e =>
              NuxQueueUi.error(
                `NUX dialogs: failed to upsert '${id}' NUX`,
                {safeMessage: JsPromise.rawMessage(e)},
              )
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
            : ReactElements.falseNode,
          activeNux === Some(NuxQueueUi.groupNux)
            ? <GroupChatsAnnouncement />
            : ReactElements.falseNode,
          // Always keep invite-friends control mounted across its handoff.
          <InviteFriendsAnnouncement />,
        ]),
      },
    )
  }
}

let \"NuxDialogs" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let {currentAccount} = NuxQueueUi.useSession()
  let {data: preferences} = NuxQueueUi.usePreferencesQuery()
  let profile = ProfileQueries.useProfileQuery({
    did: currentAccount->Nullable.toOption->Option.map(account => account.did),
    staleTime: QueryTiming.staleForever,
  })->ReactQuery.fullDataObserved
  let onboardingActive = NuxQueueUi.useOnboardingState().isActive
  if onboardingActive {
    React.null
  } else {
    switch (currentAccount, preferences, profile) {
    | (Nullable.Value(currentAccount), Nullable.Value(preferences), Nullable.Value(currentProfile))
      if JsValue.isTruthy(ProfileModeration.createdAt(currentProfile)) &&
      ProfileModeration.createdAt(currentProfile) !== Nullable.make("0001-01-01T00:00:00.000Z") =>
      <Inner currentAccount currentProfile preferences />
    | _ => React.null
    }
  }
})
