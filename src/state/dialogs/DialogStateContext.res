type activeDialogs = React.ref<Map.t<string, React.ref<Nullable.t<DialogTypes.controlRef>>>>
type openDialogs = React.ref<Set.t<string>>
// The legacy pre-provider contexts were empty objects, not null. Optional
// fields faithfully represent that boundary; the mounted provider supplies all.
type state = {activeDialogs?: activeDialogs, openDialogs?: openDialogs}

type controls = {
  closeAllDialogs?: unit => bool,
  setDialogIsOpen?: (string, bool) => unit,
  setFullyExpandedCount?: ReactState.IntUpdate.update => unit,
}

let stateContext: React.Context.t<state> = React.createContext(({}: state))
ReactState.setContextDisplayName(stateContext, "DialogContext")
let controlsContext: React.Context.t<controls> = React.createContext(({}: controls))
ReactState.setContextDisplayName(controlsContext, "DialogControlContext")
let expandedCountContext = React.createContext(0)
ReactState.setContextDisplayName(expandedCountContext, "DialogFullyExpandedCountContext")
let useDialogStateContext = () => React.useContext(stateContext)
let useDialogStateControlContext = () => React.useContext(controlsContext)
let useDialogFullyExpandedCountContext = () => React.useContext(expandedCountContext)
