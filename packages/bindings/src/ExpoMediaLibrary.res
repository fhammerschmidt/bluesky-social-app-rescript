@notUndefined
type album

type asset

@unboxed
type expiration = | @as("never") Never | Timestamp(float)

type permissionStatus = [#undetermined | #granted | #denied]
type granularPermission = [#audio | #photo | #video]

type permissionResponse = {
  status: permissionStatus,
  canAskAgain: bool,
  granted: bool,
  expires: expiration,
  accessPrivileges?: [#all | #limited | #none],
}

@get external granted: permissionResponse => bool = "granted"
@get external canAskAgain: permissionResponse => bool = "canAskAgain"
@get external status: permissionResponse => permissionStatus = "status"

type permissionOptions = {
  granularPermissions?: array<granularPermission>,
  get?: bool,
  writeOnly?: bool,
}

type permissionAccess = (
  Nullable.t<permissionResponse>,
  unit => promise<permissionResponse>,
  unit => promise<permissionResponse>,
)

// The native exports are the real SDK classes, not reconstructed wrappers.
// This models the static methods used by the app without changing their identity.
type albumApi = {
  create: (string, array<string>) => promise<album>,
  get: string => promise<Null.t<album>>,
}

type assetApi = {create: (string, option<album>) => promise<asset>}
@module("expo-media-library") external albums: albumApi = "Album"
@module("expo-media-library") external assets: assetApi = "Asset"

// The unboxed one-case values preserve first-class native function identity
// and argument count, rather than asking FFI to synthesize a call wrapper.
@unboxed
type requestPermissionsFunction =
  | RequestPermissions(
      (option<bool>, option<array<granularPermission>>) => promise<permissionResponse>,
    )

@unboxed
type usePermissionsFunction = UsePermissions(option<permissionOptions> => permissionAccess)

@module("expo-media-library")
external requestPermissions: requestPermissionsFunction = "requestPermissionsAsync"

@module("expo-media-library")
external usePermissions: usePermissionsFunction = "usePermissions"

@module("expo") @scope("PermissionStatus")
external undetermined: permissionStatus = "UNDETERMINED"

@send external createAsset: (assetApi, string) => promise<asset> = "create"
