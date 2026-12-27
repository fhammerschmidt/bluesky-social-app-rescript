type state = {
  labelDefs: dict<array<SdkModerationTypes.interpretedLabelDefinition>>,
  labelers: array<ProfileModeration.labeler>,
}

@module("#/state/queries/preferences")
external useLabelDefinitionsQuery: unit => state = "useLabelDefinitionsQuery"

let stateContext = PreferenceBooleans.createContext(
  "LabelDefsStateContext",
  {labelDefs: dict{}, labelers: []},
)

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) =>
  <StateProvider value={useLabelDefinitionsQuery()}>
    {children->Option.getOr(React.null)}
  </StateProvider>

let \"Provider" = make
let useLabelDefinitions = () => React.useContext(stateContext)
