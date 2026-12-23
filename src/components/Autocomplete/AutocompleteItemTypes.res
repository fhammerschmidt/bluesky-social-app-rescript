module Profile = Bindings.ProfileModeration

@tag("type")
type t =
  | @as("profile") Profile({key: string, profile: Profile.view})
  | @as("tag") Tag({key: string})
  | @as("emoji") Emoji({key: string})
  | @as("search") Search({key: string, value: string})
  | @as("topic") Topic({key: string, value: string})
