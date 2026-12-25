let \"Album": ExpoMediaLibrary.albumApi
let \"Asset": ExpoMediaLibrary.assetApi

let requestPermissionsAsync: (
  option<bool>,
  option<array<ExpoMediaLibrary.granularPermission>>,
) => promise<ExpoMediaLibrary.permissionResponse>

let usePermissions: option<ExpoMediaLibrary.permissionOptions> => ExpoMediaLibrary.permissionAccess
