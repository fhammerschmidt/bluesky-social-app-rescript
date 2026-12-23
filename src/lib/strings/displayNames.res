type moderation = Bindings.ProfileModeration.ui
@get external blur: moderation => bool = "blur"

type displayIdentity = {
  handle: Nullable.t<string>,
  displayName: Nullable.t<string>,
}

// Check marks are removed so they cannot impersonate status badges.
let checkMarks = /[\u2705\u2713\u2714\u2611]/gu
let controlChars = /[\u0000-\u001F\u007F-\u009F\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]/g
let multipleSpaces = /[\s][\s\u200B]+/g

let sanitizeDisplayName = (str, moderation: Nullable.t<moderation>) => {
  let blurred = switch moderation {
  | Value(moderation) => moderation->blur
  | Null | Undefined => false
  }
  if blurred {
    ""
  } else if str->Type.typeof == #string {
    str
    ->String.replaceRegExp(checkMarks, "")
    ->String.replaceRegExp(controlChars, "")
    ->String.replaceRegExp(multipleSpaces, " ")
    ->String.trim
  } else {
    ""
  }
}

let combinedDisplayName = identity => {
  let handle = identity.handle
  let displayName = identity.displayName
  switch handle {
  | Value(handle) if handle != "" =>
    switch displayName {
    | Value(displayName) if displayName != "" =>
      sanitizeDisplayName(displayName, Nullable.undefined) ++ " (@" ++ handle ++ ")"
    | _ => "@" ++ handle
    }
  | _ => ""
  }
}
