@tag("type")
type setting =
  | @as("everybody") Everybody({})
  | @as("nobody") Nobody({})
  | @as("mention") Mention({})
  | @as("following") Following({})
  | @as("followers") Followers({})
  | @as("list") List({list: string})

type rule = dict<unknown>
type rules = array<rule>

@get external kind: setting => string = "type"
@get external listUri: setting => string = "list"
