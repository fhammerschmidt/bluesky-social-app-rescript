type profile = Bindings.ProfileModeration.view
type feed = RescriptAtproto.FeedView.t
type pack = RescriptAtproto.StarterPackView.t<profile>
type step = [#Details | #Profiles | #Feeds]
type direction = [#Backward | #Forward]

@tag("type")
type action =
  | Next({})
  | Back({})
  | SetCanNext({canNext: bool})
  | SetName({name: string})
  | SetDescription({description: string})
  | AddProfile({profile: profile})
  | RemoveProfile({profileDid: string})
  | AddFeed({feed: feed})
  | RemoveFeed({feedUri: string})
  | SetProcessing({processing: bool})
  | SetError({error: string})

type state = {
  canNext: bool,
  currentStep: step,
  name?: string,
  description?: string,
  profiles: array<profile>,
  profileLimit: float,
  feeds: array<feed>,
  processing: bool,
  error?: string,
  transitionDirection: direction,
  targetDid: option<string>,
}

let steps = [#Details, #Profiles, #Feeds]
type context = (state, action => unit)
// Match the original context's deliberately empty fallback outside the provider.
external emptyState: dict<unknown> => state = "%identity"
let context: React.Context.t<context> = React.createContext((emptyState(dict{}), _ => ()))
context->Bindings.ReactState.setContextDisplayName("StarterPackWizardStateContext")
let useWizardState = () => React.useContext(context)
type toastOptions = {@as("type") kind: [#info]}
@module("#/components/Toast") external toast: (string, toastOptions) => unit = "show"

let reducer = (state: state, action: action) =>
  switch action {
  | Next(_) if state.currentStep !== #Feeds => {
      ...state,
      currentStep: steps->Array.getUnsafe(steps->Array.indexOf(state.currentStep) + 1),
      transitionDirection: #Forward,
    }
  | Back(_) if state.currentStep !== #Details => {
      ...state,
      currentStep: steps->Array.getUnsafe(steps->Array.indexOf(state.currentStep) - 1),
      transitionDirection: #Backward,
    }
  | SetName({name}) => {...state, name: name->String.slice(~start=0, ~end=50)}
  | SetDescription({description}) => {...state, description}
  | AddProfile({profile}) =>
    if state.profiles->Array.length->Int.toFloat >= state.profileLimit {
      toast(
        Bindings.Lingui.msgTag`You may only add up to ${Bindings.Lingui.Text(
          Bindings.Lingui.pluralOtherText(
            state.profileLimit,
            {other: `${String.make(state.profileLimit)} profiles`},
          ),
        )}`
        ->Bindings.Lingui.message
        ->Option.getOr(""),
        {kind: #info},
      )
      state
    } else {
      {...state, profiles: state.profiles->Array.concat([profile])}
    }
  | RemoveProfile({profileDid}) => {
      ...state,
      profiles: state.profiles->Array.filter(profile =>
        Bindings.ProfileModeration.did(profile) !== profileDid
      ),
    }
  | AddFeed({feed}) =>
    if state.feeds->Array.length >= 3 {
      toast(
        Bindings.Lingui.msgTag`You may only add up to 3 feeds`
        ->Bindings.Lingui.message
        ->Option.getOr(""),
        {kind: #info},
      )
      state
    } else {
      {...state, feeds: state.feeds->Array.concat([feed])}
    }
  | RemoveFeed({feedUri}) => {
      ...state,
      feeds: state.feeds->Array.filter(feed => RescriptAtproto.FeedView.uri(feed) !== feedUri),
    }
  | SetProcessing({processing}) => {...state, processing}
  | Next(_) | Back(_) | SetCanNext(_) | SetError(_) => state
  }

type profileConfig = {limit: float}
type feature
@get external starterPacksConfig: PostUi.features => feature = "StarterPacksConfig"
@send external getValue: (PostUi.features, feature, profileConfig) => profileConfig = "getValue"
@module("#/lib/constants") external defaultSize: float = "STARTER_PACK_DEFAULT_SIZE"
@module("#/lib/constants") external maxSize: float = "STARTER_PACK_MAX_SIZE"

type props = {
  starterPack: Nullable.t<pack>,
  listItems: Nullable.t<array<RescriptAtproto.Graph.listItemView>>,
  targetProfile: profile,
  children: React.element,
}

let \"Provider" = React.component(({starterPack, listItems, targetProfile, children}: props) => {
  let features = PostUi.useAnalytics()->PostUi.features
  let {limit: configuredProfileLimit} =
    features->getValue(features->starterPacksConfig, {limit: defaultSize})
  let profileLimit = Math.min(configuredProfileLimit, maxSize)
  let createInitialState = _ => {
    let targetDid = switch Nullable.make(targetProfile) {
    | Nullable.Value(profile) => Some(Bindings.ProfileModeration.did(profile))
    | _ => None
    }
    let initial = {
      canNext: true,
      currentStep: #Details,
      profiles: [targetProfile],
      profileLimit,
      feeds: [],
      processing: false,
      transitionDirection: #Forward,
      targetDid,
    }
    switch starterPack {
    | Nullable.Value(pack) =>
      switch LexiconBindings.asMatch(
        LexiconBindings.starterPack,
        RescriptAtproto.StarterPackView.record(pack),
      ) {
      | Nullable.Value(record) => {
          ...initial,
          name: record.name,
          description: ?(record.description->Nullable.toOption),
          profiles: listItems
          ->Nullable.toOption
          ->Option.mapOr([], items =>
            items
            ->Array.filter(
              item => !Bindings.JsValue.isTruthy(RescriptAtproto.Graph.subjectOptedOut(item)),
            )
            ->Array.map(Bindings.ProfileModeration.listItemSubjectProfile)
          ),
          feeds: RescriptAtproto.StarterPackView.feeds(pack)->Nullable.toOption->Option.getOr([]),
        }
      | _ => initial
      }
    | _ => initial
    }
  }
  let (state, dispatch) = React.useReducerWithMapState(reducer, Null.null, createInitialState)
  React.jsx(React.Context.provider(context), {value: (state, dispatch), children})
})

let make = \"Provider"
