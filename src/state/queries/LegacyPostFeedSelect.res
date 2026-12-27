module Types = LegacyPostFeedTypes
module Post = RescriptAtproto.PostView

type args = {
  feedTuners: array<FeedTuner.tunerFn>,
  moderationOpts: option<ProfileModeration.options>,
  ignoreFilterFor: option<string>,
  isDiscover: bool,
}

type run = {data: Types.unselectedData, result: Types.data, args: args}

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

let selectSlice = (args: args, slice: FeedSlice.t): option<Types.slice> => {
  let moderations =
    slice.items->Array.map(item =>
      PostModeration.moderatePost(item.post, args.moderationOpts->Option.getUnsafe)
    )
  let passed = ref(true)
  for index in 0 to slice.items->Array.length - 1 {
    let item = slice.items->Array.getUnsafe(index)
    let moderation = moderations->Array.getUnsafe(index)
    let ignoreFilter = Some(Post.authorDid(item.post)) === args.ignoreFilterFor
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
    if args.isDiscover {
      seen(slice.items->Array.map(item => seenPost(slice, item.post)))
    }
    Some({
      Types.reactKey: slice.reactKey,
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
          Types.reactKey: `${slice.reactKey}-${Int.toString(index)}-${uri}`,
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

let select = (lastRun: React.ref<option<run>>, args, data: Types.unselectedData): Types.data => {
  let tuner = FeedTuner.make(args.feedTuners)
  let reusedPages = []
  switch lastRun.current {
  | Some(last) if sameArgs(args, last.args) =>
    for index in 0 to data.pages->Array.length - 1 {
      let page = data.pages->Array.getUnsafe(index)
      switch last.data.pages->Array.get(index) {
      | Some(previous) if page === previous =>
        reusedPages->Array.push(last.result.pages->Array.getUnsafe(index))->ignore
        // Advance the new tuner across reused raw data to preserve selection.
        FeedTuner.tune(tuner, previous.feed, false)->ignore
      | _ => break
      }
    }
  | _ => ()
  }
  let pages = Array.concat(
    reusedPages,
    data.pages
    ->Array.slice(~start=reusedPages->Array.length)
    ->Array.map(page => {
      Types.api: page.api,
      tuner,
      cursor: page.cursor,
      fetchedAt: page.fetchedAt,
      slices: FeedTuner.tune(tuner, page.feed, false)->Array.filterMap(selectSlice(args, ...)),
    }),
  )
  let result: Types.data = {pageParams: data.pageParams, pages}
  lastRun.current = Some({data, result, args})
  result
}

let itemCount = (data: option<Types.data>) => {
  let total = ref(0.)
  for page of data->Option.map(data => data.pages)->Option.getOr([])->Array.asIterable {
    for slice of page.slices->Array.asIterable {
      total := total.contents + slice.items->Array.length->Int.toFloat
    }
  }
  total.contents
}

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
