type prefs = {moderationPrefs: SdkModerationTypes.fullPrefs}
type query = {data: option<prefs>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

@module("#/state/queries/preferences/const")
external loggedOutLabelPrefs: dict<SdkModerationTypes.labelPreference> =
  "DEFAULT_LOGGED_OUT_LABEL_PREFERENCES"

let moderationOptsContext = PreferenceBooleans.createContext(
  "ModerationOptsContext",
  (None: option<ProfileModeration.options>),
)

let moderationOptsOverrideContext = PreferenceBooleans.createContext(
  "ModerationOptsOverrideContext",
  (None: option<ProfileModeration.options>),
)

module StateProvider = {
  let make = React.Context.provider(moderationOptsContext)
}

// Read the closest override at the consumer, below the root provider.
let useModerationOpts = () => {
  let override = React.useContext(moderationOptsOverrideContext)
  let current = React.useContext(moderationOptsContext)
  override->Option.orElse(current)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let {currentAccount} = SessionAccount.useSession()
  let {data} = usePreferencesQuery()
  let {labelDefs} = LabelDefinitions.useLabelDefinitions()
  let hiddenPosts = HiddenPosts.useHiddenPosts()
  let userDid = currentAccount->Option.map(account => account.did)
  let moderationPrefs = data->Option.map(p => p.moderationPrefs)
  let value = React.useMemo4(() =>
    switch moderationPrefs {
    | None => None
    | Some(prefs) =>
      let labelers = if prefs.labelers->Array.length > 0 {
        prefs.labelers
      } else {
        RescriptAtproto.Client.appLabelers->Array.map((did): SdkModerationTypes.prefsLabeler => {
          did,
          labels: loggedOutLabelPrefs,
        })
      }
      Some(
        (
          {
            userDid,
            prefs: {...prefs, labelers, hiddenPosts: hiddenPosts->Option.getOr([])},
            labelDefs,
          }: ProfileModeration.options
        ),
      )
    }
  , (userDid, labelDefs, moderationPrefs, hiddenPosts))
  <StateProvider value>{children->Option.getOr(React.null)}</StateProvider>
}

let \"Provider" = make
