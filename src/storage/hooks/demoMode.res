let useDemoMode = () => {
  let (value, setter) = Storage.Device.useValue(StorageKeys.Device.demoMode)
  (value->Option.getOr(false), setter)
}
