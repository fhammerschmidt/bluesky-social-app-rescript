module Profile = ProfileModeration

@tag("type")
type t =
  | @as("profile") Profile({key: string, value: string, profile: Profile.view})
  | @as("tag") Tag({key: string, value: string, tag: string})
  | @as("emoji") Emoji({key: string, value: string, emoji: EmojiMart.emoji})
  | @as("search") Search({key: string, value: string})
  | @as("topic")
  Topic({
      key: string,
      value: string,
      postCount: float,
      trending: bool,
      startsSection: bool,
      endsSection: bool,
    })

type kind = [#profile | #tag | #emoji | #search]

let key = (item: t) =>
  switch item {
  | Profile({key}) | Tag({key}) | Emoji({key}) | Search({key}) | Topic({key}) => key
  }

let value = item =>
  switch item {
  | Profile({value}) | Tag({value}) | Emoji({value}) | Search({value}) | Topic({value}) => value
  }
