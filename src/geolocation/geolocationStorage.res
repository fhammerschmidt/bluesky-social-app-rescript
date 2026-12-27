type storage
@module("#/storage") external device: storage = "device"

@module("#/storage") @scope("device")
external get: array<string> => option<GeolocationTypes.t> = "get"

@module("#/storage") @scope("device")
external set: (array<string>, option<GeolocationTypes.t>) => unit = "set"

@module("#/storage")
external useStorage: (
  storage,
  array<string>,
) => (option<GeolocationTypes.t>, option<GeolocationTypes.t> => unit) = "useStorage"
