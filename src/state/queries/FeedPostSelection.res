module Post = RescriptAtproto.PostView
module Api = FeedApiTypes

type item = {
  @as("_reactKey") reactKey: string,
  uri: string,
  post: Post.t,
  record: FeedSlice.postRecord,
  postNumbering: option<FeedSlice.numbering>,
  moderation: ProfileModeration.decision,
  parentAuthor: option<ProfileModeration.view>,
  isParentBlocked: bool,
  isParentNotFound: bool,
}

type t = {
  @as("_reactKey") reactKey: string,
  @as("_isFeedPostSlice") isFeedPostSlice: bool,
  isIncompleteThread: bool,
  isFallbackMarker: bool,
  feedContext: option<string>,
  reqId: option<string>,
  reason: option<Api.reason>,
  feedPostUri: string,
  items: array<item>,
}

type args = {
  feedTuners: array<FeedTuner.tunerFn>,
  moderationOpts: option<ProfileModeration.options>,
  ignoreFilterFor: option<string>,
  isDiscover: bool,
}

type seenPost = {
  feedContext: option<string>,
  reqId: option<string>,
  likeCount: float,
  repostCount: float,
  replyCount: float,
  isFollowedBy: bool,
  uri: string,
}

@module("#/state/userActionHistory") external seen: array<seenPost> => unit = "seen"

let seenPost = (slice, post) => {
  feedContext: FeedSlice.feedContext(slice),
  reqId: FeedSlice.reqId(slice),
  likeCount: Post.likeCount(post)->Nullable.toOption->Option.getOr(0.),
  repostCount: Post.repostCount(post)->Nullable.toOption->Option.getOr(0.),
  replyCount: Post.replyCount(post)->Nullable.toOption->Option.getOr(0.),
  isFollowedBy: PostModeration.author(post)
  ->ProfileModeration.viewer
  ->Nullable.toOption
  ->Option.map(viewer => ProfileModeration.followedBy(viewer)->JsValue.isTruthy)
  ->Option.getOr(false),
  uri: Post.uri(post),
}

let toFeedPostSlice = (
  slice: FeedSlice.t,
  moderationOpts: option<ProfileModeration.options>,
  ignoreFilterFor: option<string>,
  isDiscover: bool,
): option<t> => {
  let moderations =
    slice.items->Array.map(item =>
      PostModeration.moderatePost(item.post, moderationOpts->Option.getUnsafe)
    )
  let passed = ref(true)
  for index in 0 to slice.items->Array.length - 1 {
    let item = slice.items->Array.getUnsafe(index)
    let moderation = moderations->Array.getUnsafe(index)
    let ignoreFilter = Some(Post.authorDid(item.post)) === ignoreFilterFor
    if ignoreFilter {
      ProfileModeration.setCauses(
        moderation,
        ProfileModeration.causes(moderation)->Array.filter(cause =>
          ProfileModeration.causeType(cause) !== "muted"
        ),
      )
    } else if ProfileModeration.ui(moderation, "contentList")->ProfileModeration.filter {
      passed := false
      break
    }
  }
  if !passed.contents {
    None
  } else {
    if isDiscover {
      seen(slice.items->Array.map(item => seenPost(slice, item.post)))
    }
    Some({
      reactKey: slice.reactKey,
      isFeedPostSlice: true,
      isIncompleteThread: slice.isIncompleteThread,
      isFallbackMarker: slice.isFallbackMarker,
      feedContext: FeedSlice.feedContext(slice),
      reqId: FeedSlice.reqId(slice),
      reason: FeedSlice.reason(slice),
      feedPostUri: slice.feedPostUri,
      items: slice.items->Array.mapWithIndex((item, index) => {
        let uri = Post.uri(item.post)
        {
          reactKey: `${slice.reactKey}-${Int.toString(index)}-${uri}`,
          uri,
          post: item.post,
          record: item.record,
          postNumbering: item.postNumbering,
          moderation: moderations->Array.getUnsafe(index),
          parentAuthor: item.parentAuthor,
          isParentBlocked: item.isParentBlocked,
          isParentNotFound: item.isParentNotFound,
        }
      }),
    })
  }
}

let sameArgs = (left: args, right: args) =>
  left.feedTuners === right.feedTuners &&
  left.moderationOpts === right.moderationOpts &&
  left.ignoreFilterFor === right.ignoreFilterFor &&
  left.isDiscover === right.isDiscover

let assertModeration = (feed: array<FeedApiTypes.item>, prefs: SdkModerationTypes.fullPrefs) => {
  if feed->Array.length > 0 {
    let hasVisiblePost = ref(false)
    for item of feed->Array.asIterable {
      let moderation = PostModeration.moderatePost(item.post, {userDid: None, prefs})
      if !(ProfileModeration.ui(moderation, "contentList")->ProfileModeration.filter) {
        hasVisiblePost := true
      }
    }
    if !hasVisiblePost.contents {
      JsExn.throw(JsError.make("FeedSignedInOnly"))
    }
  }
}
