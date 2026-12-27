type methods<'permission> = {
  getMethod: unit => promise<'permission>,
  requestMethod: unit => promise<'permission>,
}

// Consumers here read status only; the two actions retain their original identity.
@module("expo-modules-core")
external createLocationPermissionHook: methods<ExpoLocation.permission> => unit => (
  Nullable.t<ExpoLocation.permission>,
  unit => promise<ExpoLocation.permission>,
  unit => promise<ExpoLocation.permission>,
) = "createPermissionHook"
