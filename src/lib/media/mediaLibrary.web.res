let noPermissionResponse: ExpoMediaLibrary.permissionResponse = {
  status: ExpoMediaLibrary.undetermined,
  canAskAgain: true,
  granted: false,
  expires: Never,
}

let unavailable = () => JsPromise.rejectError(JsError.make("Media library is unavailable on web"))

let create = (_name, _assetRefs) => unavailable()
let get = _title => unavailable()
let \"Album": ExpoMediaLibrary.albumApi = {create, get}

let \"Asset": ExpoMediaLibrary.assetApi = {
  create: (_filePath, _album) => unavailable(),
}

let requestPermissionsAsync = (_writeOnly, _granularPermissions) =>
  Promise.resolve(noPermissionResponse)

let usePermissions = _options => {
  let getPermission = () => Promise.resolve(noPermissionResponse)
  (Nullable.null, getPermission, getPermission)
}
