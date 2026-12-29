let useDialogStateContext = DialogStateContext.useDialogStateContext
let useDialogStateControlContext = DialogStateContext.useDialogStateControlContext
let useDialogFullyExpandedCountContext = DialogStateContext.useDialogFullyExpandedCountContext

// App-owned native bottom-sheet component.
@module("@bsky.app/bottom-sheet") @scope("BottomSheetNativeComponent")
external dismissAll: unit => promise<unit> = "dismissAll"

type scopes = {disableScope: string => unit, enableScope: string => unit}
@module("#/lib/hotkeys") external useHotkeysContext: unit => scopes = "useHotkeysContext"
// A registered open dialog's ref is required to be attached, just as in the
// native control ABI; preserve an actual receiver call if it isn't.
@send external closeActiveRef: Nullable.t<DialogTypes.controlRef> => unit = "close"

module StateProvider = {
  let make = React.Context.provider(DialogStateContext.stateContext)
}

module ControlsProvider = {
  let make = React.Context.provider(DialogStateContext.controlsContext)
}

module ExpandedProvider = {
  let make = React.Context.provider(DialogStateContext.expandedCountContext)
}

@react.component
let make = (~children) => {
  let (fullyExpandedCount, setFullyExpandedCount) = ReactState.IntUpdate.useState(0)
  let {disableScope, enableScope} = useHotkeysContext()
  let activeDialogs: DialogStateContext.activeDialogs = React.useRef(Map.make())
  let openDialogs: DialogStateContext.openDialogs = React.useRef(Set.make())
  let closeAllDialogs = React.useCallback0(() => {
    if AppEnv.isWeb {
      for id of openDialogs.current->Set.asIterable {
        activeDialogs.current->Map.get(id)->Option.forEach(dialog => closeActiveRef(dialog.current))
      }
      Set.size(openDialogs.current) > 0
    } else {
      dismissAll()->ignore
      false
    }
  })
  let setDialogIsOpen = React.useCallback2((id, isOpen) => {
    if isOpen {
      openDialogs.current->Set.add(id)
    } else {
      openDialogs.current->Set.delete(id)->ignore
    }
    if Set.size(openDialogs.current) > 0 {
      disableScope("global")
    } else {
      enableScope("global")
    }
  }, (disableScope, enableScope))
  let state = React.useMemo2(
    (): DialogStateContext.state => {activeDialogs, openDialogs},
    (activeDialogs, openDialogs),
  )
  let controls = React.useMemo3(
    (): DialogStateContext.controls => {closeAllDialogs, setDialogIsOpen, setFullyExpandedCount},
    (closeAllDialogs, setDialogIsOpen, setFullyExpandedCount),
  )
  <StateProvider value=state>
    <ControlsProvider value=controls>
      <ExpandedProvider value=fullyExpandedCount>
        <GlobalDialogControls>{children}</GlobalDialogControls>
      </ExpandedProvider>
    </ControlsProvider>
  </StateProvider>
}

let \"Provider" = make
ReactState.setComponentDisplayName(make, "DialogsProvider")
