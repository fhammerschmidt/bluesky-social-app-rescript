type moderation = Bindings.ProfileModeration.ui

type displayIdentity = {
  handle: Nullable.t<string>,
  displayName: Nullable.t<string>,
}

let sanitizeDisplayName: (string, Nullable.t<moderation>) => string
let combinedDisplayName: displayIdentity => string
