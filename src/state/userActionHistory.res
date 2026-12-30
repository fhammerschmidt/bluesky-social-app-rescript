type seenPost = {
  uri: string,
  likeCount: float,
  repostCount: float,
  replyCount: float,
  isFollowedBy: bool,
  feedContext: option<string>,
  reqId?: string,
}

// The stable history object is intentionally shared with snapshot consumers;
// replace its arrays, not the object identity.
type t = {
  mutable likes: array<string>,
  mutable follows: array<string>,
  mutable followSuggestions: array<string>,
  mutable seen: array<seenPost>,
}

let history: t = {likes: [], follows: [], followSuggestions: [], seen: []}
let getActionHistory = () => history

let useActionHistorySnapshot = () => {
  let (snapshot, _) = React.useState(() => getActionHistory())
  snapshot
}

let like = postUris =>
  history.likes = history.likes->Array.concat(postUris)->Array.slice(~start=-100)

let unlike = postUris =>
  history.likes = history.likes->Array.filter(uri => !(postUris->Array.includes(uri)))

let follow = dids => history.follows = history.follows->Array.concat(dids)->Array.slice(~start=-100)

let followSuggestion = dids =>
  history.followSuggestions =
    history.followSuggestions->Array.concat(dids)->Array.slice(~start=-100)

let unfollow = dids =>
  history.follows = history.follows->Array.filter(did => !(dids->Array.includes(did)))

let seen = posts => history.seen = history.seen->Array.concat(posts)->Array.slice(~start=-100)
