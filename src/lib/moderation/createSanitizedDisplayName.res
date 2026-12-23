module Profile = Bindings.ProfileModeration
@get external displayName: Profile.view => Nullable.t<string> = "displayName"
@get external handle: Profile.view => string = "handle"

let createSanitizedDisplayName = (profile, noAt, moderation) =>
  switch profile->displayName {
  | Nullable.Value(name) if name != "" => DisplayNames.sanitizeDisplayName(name, moderation)
  | _ => Handles.sanitizeHandle(profile->handle, Some(noAt->Option.getOr(false) ? "" : "@"), None)
  }
