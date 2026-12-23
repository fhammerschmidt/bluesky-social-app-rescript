module Profile = Bindings.ProfileModeration

@tag("type")
type item =
  | @as("profile") Profile({key: string, profile: Profile.view})
  | @as("tag") Tag({key: string})
  | @as("emoji") Emoji({key: string})
  | @as("search") Search({key: string})
  | @as("topic") Topic({key: string})

// Only match the last space-delimited token.
let lastTokenOf = value =>
  value->String.splitByRegExp(/\s+/u)->Array.pop->Option.flatMap(value => value)->Option.getOr("")

// Keep earlier completed values and leave a trailing space for the next one.
let appendSelection = (value, lastToken, item) =>
  switch item {
  | Profile({profile}) =>
    let prefix = value->String.slice(~start=0, ~end=value->String.length - lastToken->String.length)
    Null.make(prefix ++ Profile.handle(profile) ++ " ")
  | _ => Null.null
  }
