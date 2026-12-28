// Both video cards and the immersive player preserve the SDK's original
// moderation UI object, with media causes appended to the base scope.
let mergeUi = (moderation, scope) => {
  let base = ProfileModeration.ui(moderation, scope)
  let media = ProfileModeration.ui(moderation, "contentMedia")
  ProfileModeration.setAlerts(
    base,
    Array.concat(ProfileModeration.alerts(base), ProfileModeration.alerts(media)),
  )
  ProfileModeration.setBlurs(
    base,
    Array.concat(ProfileModeration.blurs(base), ProfileModeration.blurs(media)),
  )
  ProfileModeration.setFilters(
    base,
    Array.concat(ProfileModeration.filters(base), ProfileModeration.filters(media)),
  )
  ProfileModeration.setInforms(
    base,
    Array.concat(ProfileModeration.informs(base), ProfileModeration.informs(media)),
  )
  base
}
