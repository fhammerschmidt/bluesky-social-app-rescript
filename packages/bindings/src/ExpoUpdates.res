type checkStatus = {isAvailable: bool}
type reloadSpinner = {enabled: bool, color: string, size: [#large]}

type reloadScreen = {
  image: string,
  imageFullScreen: bool,
  imageResizeMode: [#cover],
  backgroundColor: string,
  spinner: reloadSpinner,
}

type reloadOptions = {reloadScreenOptions: reloadScreen}
@module("expo-updates") external isEnabled: bool = "isEnabled"

@module("expo-updates")
external checkForUpdateAsync: unit => promise<checkStatus> = "checkForUpdateAsync"

@module("expo-updates") external fetchUpdateAsync: unit => promise<unknown> = "fetchUpdateAsync"
@module("expo-updates") external reloadAsync: reloadOptions => promise<unit> = "reloadAsync"

@tag("isAvailable")
type deploymentCheck = | @as(true) Available({}) | @as(false) Unavailable({reason: option<string>})

@module("expo-updates")
external checkDeployment: unit => promise<deploymentCheck> = "checkForUpdateAsync"

type updateManifest = {id: string}

@tag("isNew")
type fetchedDeployment = | @as(true) NewUpdate({manifest: updateManifest}) | @as(false) NotNew({})

@module("expo-updates")
external fetchDeployment: unit => promise<fetchedDeployment> = "fetchUpdateAsync"

@module("expo-updates")
external setExtraParamAsync: (string, string) => promise<unit> = "setExtraParamAsync"

type metadata = {channel: unknown}
type runningManifest = {metadata: Nullable.t<metadata>}

type running = {
  channel?: string,
  updateId?: string,
  manifest: Nullable.t<runningManifest>,
  isEmergencyLaunch: bool,
  emergencyLaunchReason: Nullable.t<string>,
}

type updates = {currentlyRunning: option<running>, isUpdatePending: bool}
@module("expo-updates") external useUpdates: unit => updates = "useUpdates"

@module("expo-updates") @scope("UpdateCheckResultNotAvailableReason")
external previouslyFailedReason: string = "UPDATE_PREVIOUSLY_FAILED"
