type logContext = [#FeedItem | #PostThreadItem | #Post | #ImmersiveVideo]
type via = PostActions.reference
type toggle<'state> = (unit => promise<'state>, unit => promise<'state>)

let usePostLikeMutationQueue: (
  RescriptAtproto.PostView.t,
  option<via>,
  option<string>,
  logContext,
) => toggle<option<string>>

let usePostRepostMutationQueue: (
  RescriptAtproto.PostView.t,
  option<via>,
  option<string>,
  logContext,
) => toggle<option<string>>

type uriInput = {uri: string}
let usePostDeleteMutation: unit => ReactQuery.variableMutationResult<uriInput, unit>

let useThreadMuteMutationQueue: (
  RescriptAtproto.PostView.t,
  string,
) => (bool, unit => promise<bool>, unit => promise<bool>)
