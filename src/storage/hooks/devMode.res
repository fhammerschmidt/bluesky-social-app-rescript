let useDevMode = () => {
  let (value, setter) = Storage.Device.useValue(StorageKeys.Device.devMode)
  (value->Option.getOr(false), setter)
}

@val external dev: bool = "__DEV__"
let cache = ref(None)

// Cache the production setting until the app reloads.
let isDevMode = () =>
  if dev {
    true
  } else {
    switch cache.contents {
    | Some(value) => value
    | None =>
      let value =
        Storage.Device.getNullable(StorageKeys.Device.devMode)
        ->Nullable.toOption
        ->Option.getOr(false)
      cache.contents = Some(value)
      value
    }
  }
