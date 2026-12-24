let noPermissionResponse: Bindings.ExpoMediaLibrary.permissionResponse = {
  status: Bindings.ExpoMediaLibrary.undetermined,
  canAskAgain: true,
  granted: false,
  expires: Never,
}

let unavailable = () =>
  Bindings.JsPromise.rejectError(JsError.make("Media library is unavailable on web"))

let create = (_name, _assetRefs) => unavailable()
let get = _title => unavailable()
let \"Album": Bindings.ExpoMediaLibrary.albumApi = {create, get}

let \"Asset": Bindings.ExpoMediaLibrary.assetApi = {
  create: (_filePath, _album) => unavailable(),
}

let requestPermissionsAsync = (_writeOnly, _granularPermissions) =>
  Promise.resolve(noPermissionResponse)

let usePermissions = _options => {
  let getPermission = () => Promise.resolve(noPermissionResponse)
  (Nullable.null, getPermission, getPermission)
}
