// The SDK accepts unspecced fields on this record. Keep the actual foreign
// record and copy its own data properties so mutations don't discard them.
type guide
type guideName = [#"like-10-and-follow-7" | #"follow-10"]
type action = [#like | #follow]
type kind = LikeAndFollow | FollowOnly | Other
@get external guideKind: guide => string = "guide"
@get external numLikesRaw: guide => unknown = "numLikes"
@get external numFollowsRaw: guide => unknown = "numFollows"
@get external isComplete: guide => bool = "isComplete"
@set external setNumLikes: (guide, float) => unit = "numLikes"
@set external setNumFollows: (guide, float) => unit = "numFollows"

let kind = guide =>
  switch guideKind(guide) {
  | "like-10-and-follow-7" => LikeAndFollow
  | "follow-10" => FollowOnly
  | _ => Other
  }

let normalizedNumber = value => {
  let number = JsValue.toNumberValue(value)
  JsValue.isTruthy(number) ? number : 0.
}

let numLikes = guide => normalizedNumber(numLikesRaw(guide))
let numFollows = guide => normalizedNumber(numFollowsRaw(guide))

@tag("guide")
type newGuide =
  | @as("like-10-and-follow-7")
  LikeAndFollowGuide({numLikes: float, numFollows: float, isComplete: bool})
  | @as("follow-10") FollowOnlyGuide({numFollows: float, isComplete: bool})

external fromNewGuide: newGuide => guide = "%identity"
external fromCopiedGuide: dict<unknown> => guide = "%identity"

let copyGuide = guide =>
  if AppEnv.isWeb {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, guide)
    fromCopiedGuide(copy)
  } else {
    JsObject.copy(guide)
  }

let copyAndUpdate = (guide, update) =>
  if AppEnv.isWeb {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, guide)
    JsObject.copyOwnEnumerableTo(copy, update)
    fromCopiedGuide(copy)
  } else {
    JsObject.copyWithOverrides(guide, update)
  }

let normalizeGuide = guide => {
  let guide = copyGuide(guide)
  switch kind(guide) {
  | LikeAndFollow =>
    guide->setNumLikes(numLikes(guide))
    guide->setNumFollows(numFollows(guide))
  | FollowOnly => guide->setNumFollows(numFollows(guide))
  | Other => ()
  }
  guide
}

type guideActions = {@as("Like") like: [#like], @as("Follow") follow: [#follow]}
let \"ProgressGuideAction" = {like: #like, follow: #follow}

type controls = {
  startProgressGuide: guideName => unit,
  endProgressGuide: unit => unit,
  captureAction: (action, option<float>) => unit,
}

let progressContext = React.createContext((None: option<guide>))
ReactState.setContextDisplayName(progressContext, "ProgressGuideContext")

let controlsContext = React.createContext({
  startProgressGuide: _ => (),
  endProgressGuide: () => (),
  captureAction: (_, _) => (),
})

ReactState.setContextDisplayName(controlsContext, "ProgressGuideControlContext")

module StateProvider = {
  let make = React.Context.provider(progressContext)
}

module ControlsProvider = {
  let make = React.Context.provider(controlsContext)
}

let useProgressGuide = (name: guideName) =>
  switch React.useContext(progressContext) {
  | Some(guide) if guideKind(guide) === (name :> string) => Some(guide)
  | _ => None
  }

let useProgressGuideControls = () => React.useContext(controlsContext)

type appState = {activeProgressGuide: Nullable.t<guide>}
type preferences = {bskyAppState: Nullable.t<appState>}
type query = {data: Nullable.t<preferences>}

type mutation = {
  mutateAsync: option<guide> => promise<unit>,
  variables: option<guide>,
  isPending: bool,
}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

@module("#/state/queries/preferences")
external useSetActiveProgressGuideMutation: unit => mutation = "useSetActiveProgressGuideMutation"

type toastHandle = ProgressGuideToast.handle

let openToast = (toastRef: React.ref<Nullable.t<toastHandle>>) =>
  switch Nullable.toOption(toastRef.current) {
  | Some(handle) => handle.open_()
  | None => ()
  }

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let {data: preferences} = usePreferencesQuery()
  let {mutateAsync, variables, isPending} = useSetActiveProgressGuideMutation()
  let activeProgressGuide = React.useMemo3(() => {
    let raw = if isPending {
      variables
    } else {
      let? Some(preferences) = Nullable.toOption(preferences)
      let? Some(appState) = Nullable.toOption(preferences.bskyAppState)
      Nullable.toOption(appState.activeProgressGuide)
    }
    raw->Option.map(normalizeGuide)
  }, (isPending, variables, preferences))
  let (localGuideState, setLocalGuideState) = ReactState.useOptionalDispatchState()
  switch (activeProgressGuide, localGuideState) {
  | (Some(guide), None) => ReactState.dispatchValue(setLocalGuideState)(Some(guide))
  | _ => ()
  }
  let firstLikeToast = React.useRef((Nullable.null: Nullable.t<toastHandle>))
  let fifthLikeToast = React.useRef((Nullable.null: Nullable.t<toastHandle>))
  let tenthLikeToast = React.useRef((Nullable.null: Nullable.t<toastHandle>))
  let fifthFollowToast = React.useRef((Nullable.null: Nullable.t<toastHandle>))
  let tenthFollowToast = React.useRef((Nullable.null: Nullable.t<toastHandle>))
  let controls = React.useMemo4(() => {
    let commit = guide => {
      ReactState.dispatchValue(setLocalGuideState)(Some(guide))
      mutateAsync(isComplete(guide) ? None : Some(guide))->ignore
    }
    {
      startProgressGuide: name => {
        let guide = switch name {
        | #"like-10-and-follow-7" =>
          fromNewGuide(LikeAndFollowGuide({numLikes: 0., numFollows: 0., isComplete: false}))
        | #"follow-10" => fromNewGuide(FollowOnlyGuide({numFollows: 0., isComplete: false}))
        }
        ReactState.dispatchValue(setLocalGuideState)(Some(guide))
        mutateAsync(Some(guide))->ignore
      },
      endProgressGuide: () => {
        ReactState.dispatchValue(setLocalGuideState)(None)
        mutateAsync(None)->ignore
        analytics->PostUi.metricEvent(MetricEvent.progressGuideHide, {})
      },
      captureAction: (action, count) => {
        switch activeProgressGuide {
        | Some(guide) if !isComplete(guide) =>
          let count = count->Option.getOr(1.)
          let guide = switch kind(guide) {
          | LikeAndFollow =>
            let guide = switch action {
            | #like =>
              let guide = copyAndUpdate(guide, {"numLikes": numLikes(guide) + count})
              switch numLikes(guide) {
              | 1. => openToast(firstLikeToast)
              | 5. => openToast(fifthLikeToast)
              | 10. => openToast(tenthLikeToast)
              | _ => ()
              }
              guide
            | #follow => copyAndUpdate(guide, {"numFollows": numFollows(guide) + count})
            }
            numLikes(guide) >= 10. && numFollows(guide) >= 7.
              ? copyAndUpdate(guide, {"isComplete": true})
              : guide
          | FollowOnly =>
            let guide = switch action {
            | #follow =>
              let guide = copyAndUpdate(guide, {"numFollows": numFollows(guide) + count})
              switch numFollows(guide) {
              | 5. => openToast(fifthFollowToast)
              | 10. => openToast(tenthFollowToast)
              | _ => ()
              }
              guide
            | #like => guide
            }
            numFollows(guide) >= 10. ? copyAndUpdate(guide, {"isComplete": true}) : guide
          | Other => guide
          }
          commit(guide)
        | _ => ()
        }
      },
    }
  }, (analytics, activeProgressGuide, mutateAsync, setLocalGuideState))
  let localGuideKind = localGuideState->Option.map(guideKind)
  // Original React Compiler caches the five toast elements by locale and guide kind.
  let toastElements = React.useMemo2(() =>
    switch localGuideKind {
    | Some("like-10-and-follow-7") =>
      <>
        <ProgressGuideToast
          ref={ReactRef.Object(firstLikeToast)}
          title={translate(Lingui.msgTag`Your first like!`)}
          subtitle={translate(Lingui.msgTag`Like 10 posts to train the Discover feed`)}
        />
        <ProgressGuideToast
          ref={ReactRef.Object(fifthLikeToast)}
          title={translate(Lingui.msgTag`Half way there!`)}
          subtitle={translate(Lingui.msgTag`Like 10 posts to train the Discover feed`)}
        />
        <ProgressGuideToast
          ref={ReactRef.Object(tenthLikeToast)}
          title={translate(Lingui.msgTag`Task complete - 10 likes!`)}
          subtitle={translate(Lingui.msgTag`The Discover feed now knows what you like`)}
        />
        <ProgressGuideToast
          ref={ReactRef.Object(fifthFollowToast)}
          title={translate(Lingui.msgTag`Half way there!`)}
          subtitle={translate(Lingui.msgTag`Follow 10 accounts`)}
        />
        <ProgressGuideToast
          ref={ReactRef.Object(tenthFollowToast)}
          title={translate(Lingui.msgTag`Task complete - 10 follows!`)}
          subtitle={translate(Lingui.msgTag`You've found some people to follow`)}
        />
      </>
    | _ => React.null
    }
  , (translate, localGuideKind))
  <StateProvider value=localGuideState>
    <ControlsProvider value=controls>
      {children->Option.getOr(React.null)}
      {toastElements}
    </ControlsProvider>
  </StateProvider>
}

let \"Provider" = make
