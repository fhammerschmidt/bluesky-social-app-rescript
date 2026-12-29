@module("#/storage") @scope("device")
external getDevice: array<string> => Nullable.t<string> = "get"

@module("#/storage") @scope("device") external setDevice: (array<string>, string) => unit = "set"
let legacyStableId = "STATSIG_LOCAL_STORAGE_STABLE_ID"
let deviceId = ref(getDevice(["deviceId"]))

let getAndMigrateDeviceId = async () => {
  switch deviceId.contents {
  | Nullable.Value(id) if id !== "" => id
  | _ =>
    let id = switch await AsyncStorage.getItem(legacyStableId) {
    | Null.Value(id) if id !== "" => id
    | _ => NativeUuid.v4()
    }
    deviceId.contents = Nullable.make(id)
    setDevice(["deviceId"], id)
    id
  }
}

let getDeviceId = () => deviceId.contents

let getDeviceIdOrThrow = () =>
  switch deviceId.contents {
  | Nullable.Value(id) if id !== "" => id
  | _ => JsExn.throw(JsError.make("deviceId is not set, call getAndMigrateDeviceId first"))
  }
