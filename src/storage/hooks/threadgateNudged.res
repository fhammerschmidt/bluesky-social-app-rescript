let useThreadgateNudged = () => {
  let (value, setter) = Storage.Device.useValue(StorageKeys.Device.threadgateNudged)
  (value->Option.getOr(false), setter)
}
