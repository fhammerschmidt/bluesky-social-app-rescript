// Structural projection of a listNotifications response; the caller owns the profile view type.
type t<'profile>
@get external reason: t<'profile> => string = "reason"
@get external author: t<'profile> => 'profile = "author"

// Grouped notification response item.
type group
@get external indexedAt: group => string = "indexedAt"
