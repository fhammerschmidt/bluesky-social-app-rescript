type state = {completed: bool, complete: unit => unit}
type loggedState = {completed: bool, nux: NuxQueries.single, completedForDevice: option<bool>}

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

let useCompletedForDevice = () => useBoolStorage(device, [PolicyUpdateConfig.activeUpdateId])

let completeNux = (save: NuxUtil.appNux => unit) =>
  save({id: PolicyUpdateConfig.activeUpdateId, completed: true, data: None})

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
    PolicyUpdateLogger.debug(PolicyUpdateLogger.logger, "syncing device state to server state")
    completeNux(save)
  } else if nuxIsReady && nuxIsCompleted && !(completedForDevice->Option.getOr(false)) {
    PolicyUpdateLogger.debug(PolicyUpdateLogger.logger, "syncing server state to device state")
    setCompletedForDevice(true)
  }
}

type input = {enabled: bool}

let usePolicyUpdateState = ({enabled}: input): state => {
  let nux = NuxQueries.useNux(PolicyUpdateConfig.activeUpdateId)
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
      PolicyUpdateLogger.debugWith(
        PolicyUpdateLogger.logger,
        "state",
        {completed, nux, completedForDevice},
      )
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
          PolicyUpdateLogger.debug(PolicyUpdateLogger.logger, "user completed")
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
    PolicyUpdateLogger.debug(
      PolicyUpdateLogger.logger,
      "preemptively completing active policy update",
    )
    setCompletedForDevice(true)
  }, [setCompletedForDevice])
}
