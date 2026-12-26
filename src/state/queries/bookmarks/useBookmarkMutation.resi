@tag("action")
type mutationArgs =
  | @as("create") Create({post: RescriptAtproto.PostView.t})
  | @as("delete") Delete({uri: string})

let useBookmarkMutation: unit => ReactQuery.variableMutationResult<mutationArgs, unit>
