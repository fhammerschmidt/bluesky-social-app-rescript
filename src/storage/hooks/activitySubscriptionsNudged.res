let useActivitySubscriptionsNudged = () => {
  let (value, setter) = Storage.Device.useValue(StorageKeys.Device.activitySubscriptionsNudged)
  (value->Option.getOr(false), setter)
}
