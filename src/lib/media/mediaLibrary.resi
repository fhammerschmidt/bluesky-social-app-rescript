let \"Album": Bindings.ExpoMediaLibrary.albumApi
let \"Asset": Bindings.ExpoMediaLibrary.assetApi

let requestPermissionsAsync: (
  option<bool>,
  option<array<Bindings.ExpoMediaLibrary.granularPermission>>,
) => promise<Bindings.ExpoMediaLibrary.permissionResponse>

let usePermissions: option<
  Bindings.ExpoMediaLibrary.permissionOptions,
> => Bindings.ExpoMediaLibrary.permissionAccess
