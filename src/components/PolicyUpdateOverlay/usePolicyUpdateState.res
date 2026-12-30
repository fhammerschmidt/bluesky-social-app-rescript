type state = {completed: bool, complete: unit => unit}

type flags = {
  nuxIsReady: bool,
  nuxIsCompleted: bool,
  nuxIsOptimisticallyCompleted: bool,
  completedForDevice: option<bool>,
}

type syncInput = {
  nuxIsReady: bool,
  nuxIsCompleted: bool,
  nuxIsOptimisticallyCompleted: bool,
  completedForDevice: option<bool>,
  save: NuxUtil.appNux => unit,
  setCompletedForDevice: bool => unit,
}

type storage
@module("#/storage") external device: storage = "device"

@module("#/storage")
external useBoolStorage: (storage, array<string>) => (option<bool>, bool => unit) = "useStorage"

@module("#/components/PolicyUpdateOverlay/config")
external activeUpdateId: string = "ACTIVE_UPDATE_ID"

@module("#/components/PolicyUpdateOverlay/logger") @scope("logger")
external debug: string => unit = "debug"

@module("#/components/PolicyUpdateOverlay/logger") @scope("logger")
external debugState: (
  string,
  {completed: bool, nux: NuxQueries.single, completedForDevice: option<bool>},
) => unit = "debug"

let useCompletedForDevice = () => useBoolStorage(device, [activeUpdateId])

let completeNux = (save: NuxUtil.appNux => unit) =>
  save({id: activeUpdateId, completed: true, data: None})

let computeCompletedState = (
  {nuxIsReady, nuxIsCompleted, nuxIsOptimisticallyCompleted, completedForDevice}: flags,
) =>
  !nuxIsReady ||
  nuxIsCompleted ||
  nuxIsOptimisticallyCompleted ||
  completedForDevice->Option.getOr(false)

let syncCompletedState = (
  {
    nuxIsReady,
    nuxIsCompleted,
    nuxIsOptimisticallyCompleted,
    completedForDevice,
    save,
    setCompletedForDevice,
  }: syncInput,
) => {
  if (
    nuxIsReady &&
    !nuxIsCompleted &&
    !nuxIsOptimisticallyCompleted &&
    completedForDevice->Option.getOr(false)
  ) {
    debug("syncing device state to server state")
    completeNux(save)
  } else if nuxIsReady && nuxIsCompleted && !(completedForDevice->Option.getOr(false)) {
    debug("syncing server state to device state")
    setCompletedForDevice(true)
  }
}

type input = {enabled: bool}

let usePolicyUpdateState = ({enabled}: input): state => {
  let nux = NuxQueries.useNux(activeUpdateId)
  let {mutate: save, variables} = NuxQueries.useSaveNux()
  let deviceStorage = useCompletedForDevice()
  let (debugOverride, _) = useBoolStorage(device, ["policyUpdateDebugOverride"])
  let debugOverride = debugOverride->Option.getOr(false) && AppEnv.isDev
  React.useMemo6(() => {
    if !enabled {
      {completed: true, complete: () => ()}
    } else {
      let (nuxIsReady, nuxIsCompleted) = switch nux {
      | NuxQueries.Resolved({nux}) => (true, nux->Option.mapOr(false, value => value.completed))
      | _ => (false, false)
      }
      let nuxIsOptimisticallyCompleted = switch variables {
      | Nullable.Value(value) => value.completed
      | _ => false
      }
      let (completedForDevice, setCompletedForDevice) = deviceStorage
      let completed = computeCompletedState({
        nuxIsReady,
        nuxIsCompleted,
        nuxIsOptimisticallyCompleted,
        completedForDevice,
      })
      debugState("state", {completed, nux, completedForDevice})
      if !debugOverride {
        syncCompletedState({
          nuxIsReady,
          nuxIsCompleted,
          nuxIsOptimisticallyCompleted,
          completedForDevice,
          save,
          setCompletedForDevice,
        })
      }
      {
        completed,
        complete: () => {
          debug("user completed")
          completeNux(save)
          setCompletedForDevice(true)
        },
      }
    }
  }, (enabled, nux, save, variables, deviceStorage, debugOverride))
}

let usePreemptivelyCompleteActivePolicyUpdate = () => {
  let (_, setCompletedForDevice) = useCompletedForDevice()
  React.useCallback1(() => {
    debug("preemptively completing active policy update")
    setCompletedForDevice(true)
  }, [setCompletedForDevice])
}
