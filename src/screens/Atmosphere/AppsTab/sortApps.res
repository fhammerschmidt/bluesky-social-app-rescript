let getKnownFollowerCount = (app: UseAtmosphereAppsQuery.app) =>
  app.profile
  ->Nullable.toOption
  ->Option.flatMap(profile => ProfileModeration.viewer(profile)->Nullable.toOption)
  ->Option.flatMap(viewer => ProfileModeration.knownFollowers(viewer)->Nullable.toOption)
  ->Option.mapOr(0.0, ProfileModeration.knownFollowersCount)

// Sort a copy; stable ties retain the server's curated order.
let sortByKnownFollowers = apps => {
  let sorted = Array.copy(apps)
  JsArray.sort(sorted, (x, y) => getKnownFollowerCount(y) - getKnownFollowerCount(x))->ignore
  sorted
}
