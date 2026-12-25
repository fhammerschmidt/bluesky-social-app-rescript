module Client = RescriptAtproto.Client
module Pack = RescriptAtproto.StarterPackView
module Profile = Bindings.ProfileModeration
module Graph = RescriptAtproto.Graph

@module("#/lib/notifications/notifications")
external useRequestNotificationsPermission: unit => [#AfterOnboarding] => promise<unit> =
  "useRequestNotificationsPermission"

@module("#/state/preferences/used-starter-packs")
external useSetHasCheckedForStarterPack: unit => bool => unit = "useSetHasCheckedForStarterPack"

type progressControls = {startProgressGuide: [#"follow-10"] => unit}

@module("#/state/shell/progress-guide")
external useProgressGuideControls: unit => progressControls = "useProgressGuideControls"

@module("#/logger") @scope("logger") external logInfo: string => unit = "info"

@module("#/logger") @scope("logger")
external logRawError: Bindings.JsPromise.reason => unit = "error"

@module("#/lib/constants") external bskyAppAccountDid: string = "BSKY_APP_ACCOUNT_DID"
@module("#/lib/constants") external discoverSavedFeed: dict<unknown> = "DISCOVER_SAVED_FEED"
@module("#/lib/constants") external timelineSavedFeed: dict<unknown> = "TIMELINE_SAVED_FEED"
@module("#/lib/constants") external videoSavedFeed: dict<unknown> = "VIDEO_SAVED_FEED"

// Default feed objects are spread as in the original (including extra fields).
module SavedFeedRecord: {
  let withId: dict<unknown> => RescriptAtproto.SavedFeed.write
} = {
  external asWrite: dict<unknown> => RescriptAtproto.SavedFeed.write = "%identity"

  let withId = base =>
    asWrite(dict{...base, "id": Bindings.JsValue.toUnknown(RescriptAtproto.Tid.nextString())})
}

type pack = Pack.t<Profile.view>

type setup = {
  starterPack: option<pack>,
  followDids: array<string>,
  starterPackRef: option<OnboardingFollow.packReference>,
}

type finishOperations<'saved, 'invalidated> = {
  begin: unit => unit,
  hasActivePack: unit => bool,
  readPack: unit => promise<StarterPackQueryContext.getPackResult>,
  unpack: StarterPackQueryContext.getPackResult => pack,
  onPackError: Bindings.JsPromise.reason => unit,
  selectList: option<pack> => option<Pack.list>,
  readMembers: Pack.list => promise<array<Graph.listItemView>>,
  onMembersError: Bindings.JsPromise.reason => unit,
  prepare: (option<pack>, option<array<Graph.listItemView>>) => setup,
  save: setup => promise<'saved>,
  onSaveError: Bindings.JsPromise.reason => unit,
  invalidate: unit => promise<'invalidated>,
  onInvalidateError: Bindings.JsPromise.reason => unit,
  complete: (option<pack>, option<array<Graph.listItemView>>) => unit,
}

@module("./StepFinished/finishOnboardingNative")
external finishOnboarding: finishOperations<'saved, 'invalidated> => promise<unit> =
  "finishOnboarding"

let saveInterestsAndFeeds = async (pdsClient, selectedInterests, starterPack) => {
  let _ = await Client.call(
    pdsClient,
    Bindings.BskyPreferences.setInterestsPref,
    {tags: selectedInterests},
  )
  let feedsToSave = [
    SavedFeedRecord.withId(discoverSavedFeed),
    SavedFeedRecord.withId(timelineSavedFeed),
    SavedFeedRecord.withId(videoSavedFeed),
  ]
  switch starterPack {
  | Some(pack) if Bindings.JsValue.isTruthy(pack) =>
    switch Pack.feeds(pack) {
    | Nullable.Value(feeds) if Array.length(feeds) > 0 =>
      feedsToSave->Array.pushMany(
        feeds->Array.map(feed => {
          RescriptAtproto.SavedFeed.kind: #feed,
          value: RescriptAtproto.FeedView.uri(feed),
          pinned: true,
          id: RescriptAtproto.Tid.nextString(),
        }),
      )
    | _ => ()
    }
  | _ => ()
  }
  let _ = await Client.call(pdsClient, Bindings.BskyPreferences.overwriteSavedFeeds, feedsToSave)
}

let saveProfile = async (pdsClient, ax, profileStepResults: State.profileResults, starterPack) => {
  let imageUri = profileStepResults.imageUri
  let imageMime = profileStepResults.imageMime
  let blobPromise = switch (imageUri, imageMime) {
  | (Some(uri), Some(mime)) if Bindings.JsValue.isTruthy(uri) && Bindings.JsValue.isTruthy(mime) =>
    Some(ContactImportUi.uploadBlob(pdsClient, uri, mime))
  | _ => None
  }
  let _ = await Client.call(pdsClient, Bindings.BskyProfile.upsertProfile, async existing => {
    let next: Bindings.BskyProfile.record = switch existing {
    | Nullable.Value(existing) => existing
    | _ => {}
    }
    switch blobPromise {
    | Some(pending) =>
      let res = await pending
      if Bindings.JsValue.isTruthy(res.blob) {
        Bindings.BskyProfile.setAvatar(next, ContactImportUi.requiredBlob(res))
      }
    | None => ()
    }
    switch starterPack {
    | Some(pack) if Bindings.JsValue.isTruthy(pack) =>
      Bindings.BskyProfile.setJoinedViaStarterPack(next, {uri: Pack.uri(pack), cid: Pack.cid(pack)})
    | _ => ()
    }
    next.displayName = Some("")
    if !Bindings.JsValue.isTruthy(next.createdAt) {
      next.createdAt = Some(RescriptAtproto.Syntax.toDatetimeString(Date.make()))
    }
    next
  })
  ax->PostUi.metric(
    "onboarding:finished:avatarResult",
    dict{
      "avatarResult": Bindings.JsValue.toUnknown(
        profileStepResults.isCreatedAvatar
          ? "created"
          : Bindings.JsValue.isTruthy(profileStepResults.image)
          ? "uploaded"
          : "default",
      ),
    },
  )
}

type props = {}

let \"StepFinished" = React.component((_props: props) => {
  let {state, dispatch} = State.useOnboardingInternalState()
  let ax = PostUi.useAnalytics()
  let onboardDispatch = OnboardingLayoutUi.useOnboardingDispatch()
  let (saving, setSaving) = Bindings.ReactState.useBoolState(false)
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let requestNotificationsPermission = useRequestNotificationsPermission()
  let activeStarterPack = StarterPackLandingUi.useActiveStarterPack()
  let setActiveStarterPack = StarterPackLandingUi.useSetActiveStarterPack()
  let setHasCheckedForStarterPack = useSetHasCheckedForStarterPack()
  let {startProgressGuide} = useProgressGuideControls()

  let finish = Bindings.ReactState.useCallback12(() =>
    finishOnboarding({
      begin: () => setSaving(true),
      hasActivePack: () =>
        activeStarterPack
        ->Nullable.fromOption
        ->Nullable.toOption
        ->Option.mapOr(false, pack => Bindings.JsValue.isTruthy(pack.uri)),
      readPack: () =>
        Client.call(
          appviewClient,
          StarterPackQueryContext.getStarterPack,
          {
            starterPack: Nullable.make((activeStarterPack->Option.getOrThrow).uri),
          },
        ),
      unpack: response => response.starterPack,
      onPackError: reason =>
        StarterPackScreenUi.logError("Failed to fetch Starter Pack", {safeMessage: reason}),
      selectList: starterPack =>
        starterPack
        ->Nullable.fromOption
        ->Nullable.toOption
        ->Option.flatMap(pack => Pack.list(pack)->Nullable.toOption),
      readMembers: list => ListMembersQueries.getAllListMembers(appviewClient, list.uri),
      onMembersError: reason =>
        StarterPackScreenUi.logError(
          "Failed to fetch Starter Pack list items",
          {safeMessage: reason},
        ),
      prepare: (starterPack, listItems) => {
        let followDids = Array.concat(
          [bskyAppAccountDid],
          listItems
          ->Nullable.fromOption
          ->Nullable.toOption
          ->Option.mapOr(
            [],
            items => items->Array.map(item => Graph.subjectDid(Graph.listItemSubject(item))),
          ),
        )
        let starterPackRef =
          starterPack
          ->Option.filter(Bindings.JsValue.isTruthy)
          ->Option.map(pack => {OnboardingFollow.uri: Pack.uri(pack), cid: Pack.cid(pack)})
        {starterPack, followDids, starterPackRef}
      },
      save: ({starterPack, followDids, starterPackRef}) => {
        let interestsStepResults = state.interestsStepResults
        let profileStepResults = state.profileStepResults
        let selectedInterests = interestsStepResults.selectedInterests
        Promise.all4((
          OnboardingFollow.bulkWriteFollows(pdsClient, appviewClient, followDids, starterPackRef),
          saveInterestsAndFeeds(pdsClient, selectedInterests, starterPack),
          saveProfile(pdsClient, ax, profileStepResults, starterPack),
          requestNotificationsPermission(#AfterOnboarding),
        ))
      },
      onSaveError: reason => {
        logInfo("onboarding: bulk save failed")
        logRawError(reason)
      },
      invalidate: () =>
        Promise.all2((
          Bindings.ReactQuery.invalidateQueries(
            queryClient,
            {queryKey: InterestsSettingsUi.preferencesKey},
          ),
          Bindings.ReactQuery.invalidateQueries(
            queryClient,
            {
              queryKey: ChangeHandleUi.profileKey(
                Client.did(pdsClient)->Nullable.toOption->Option.getOr(""),
              ),
            },
          ),
        )),
      onInvalidateError: logRawError,
      complete: (starterPack, listItems) => {
        setSaving(false)
        setActiveStarterPack(None)
        setHasCheckedForStarterPack(true)
        startProgressGuide(#"follow-10")
        dispatch(State.Finish({}))
        onboardDispatch(OnboardingLayoutUi.Finish({}))
        ax->PostUi.metric(
          "onboarding:finished:nextPressed",
          dict{
            "usedStarterPack": Bindings.JsValue.toUnknown(Bindings.JsValue.isTruthy(starterPack)),
            "starterPackName": Bindings.JsValue.toUnknown(
              starterPack
              ->Option.filter(Bindings.JsValue.isTruthy)
              ->Option.flatMap(
                pack =>
                  LexiconBindings.asType(LexiconBindings.starterPack, Pack.record(pack))
                  ->Nullable.toOption
                  ->Option.map(record => record.name),
              ),
            ),
            "starterPackCreator": Bindings.JsValue.toUnknown(
              starterPack
              ->Nullable.fromOption
              ->Nullable.toOption
              ->Option.map(pack => Profile.did(Pack.creator(pack))),
            ),
            "starterPackUri": Bindings.JsValue.toUnknown(
              starterPack->Nullable.fromOption->Nullable.toOption->Option.map(Pack.uri),
            ),
            "profilesFollowed": Bindings.JsValue.toUnknown(
              listItems->Nullable.fromOption->Nullable.toOption->Option.mapOr(0, Array.length),
            ),
            "feedsPinned": Bindings.JsValue.toUnknown(
              starterPack
              ->Nullable.fromOption
              ->Nullable.toOption
              ->Option.flatMap(pack => Pack.feeds(pack)->Nullable.toOption)
              ->Option.mapOr(0, Array.length),
            ),
          },
        )
        switch (starterPack, listItems) {
        | (Some(pack), Some(items)) if Bindings.JsValue.isTruthy(pack) && Array.length(items) > 0 =>
          ax->PostUi.metric(
            "starterPack:followAll",
            dict{
              "logContext": Bindings.JsValue.toUnknown("Onboarding"),
              "starterPack": Bindings.JsValue.toUnknown(Pack.uri(pack)),
              "count": Bindings.JsValue.toUnknown(Array.length(items)),
            },
          )
        | _ => ()
        }
      },
    })
  , (
    ax,
    queryClient,
    pdsClient,
    appviewClient,
    dispatch,
    onboardDispatch,
    activeStarterPack,
    state,
    requestNotificationsPermission,
    setActiveStarterPack,
    setHasCheckedForStarterPack,
    startProgressGuide,
  ))
  <ValueProposition finishOnboarding=finish saving state />
})

let make = \"StepFinished"
