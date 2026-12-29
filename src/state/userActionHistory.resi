type seenPost = {
  uri: string,
  likeCount: float,
  repostCount: float,
  replyCount: float,
  isFollowedBy: bool,
  feedContext: option<string>,
  reqId?: string,
}

type t = {
  mutable likes: array<string>,
  mutable follows: array<string>,
  mutable followSuggestions: array<string>,
  mutable seen: array<seenPost>,
}

let getActionHistory: unit => t
let useActionHistorySnapshot: unit => t
let like: array<string> => unit
let unlike: array<string> => unit
let follow: array<string> => unit
let followSuggestion: array<string> => unit
let unfollow: array<string> => unit
let seen: array<seenPost> => unit
