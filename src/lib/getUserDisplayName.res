module Profile = Bindings.ProfileModeration
@get external displayName: Profile.view => Nullable.t<string> = "displayName"
@get external handle: Profile.view => string = "handle"

let getUserDisplayName = profile =>
  DisplayNames.sanitizeDisplayName(
    switch profile->displayName {
    | Nullable.Value(name) if Bindings.JsValue.isTruthy(name) => name
    | _ => Handles.sanitizeHandle(profile->handle, Some("@"), None)
    },
    Nullable.undefined,
  )
