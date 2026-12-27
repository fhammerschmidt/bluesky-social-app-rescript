module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type mergeParams = {mergeFeedEnabled?: bool, mergeFeedSources?: array<string>}

type params = {
  client: Client.t,
  feedParams: mergeParams,
  feedTuners: array<FeedTuners.tuner>,
  userInterests?: string,
}

type source = {
  mutable cursor: option<string>,
  seenCursors: Set.t<string>,
  mutable queue: array<Types.item>,
  mutable hasMore: bool,
  fetchNext: float => promise<unit>,
}

type api = {
  mutable following: source,
  mutable customFeeds: array<source>,
  mutable feedCursor: float,
  mutable itemCursor: float,
  mutable sampleCursor: float,
  reset: unit => unit,
  peekLatest: unit => promise<option<Types.item>>,
  fetch: Types.fetchParams => promise<Types.page>,
}

type tuner
type sourceReason = {@as("$type") tag: [#reasonFeedSource], uri: string, href: string}

@module("#/lib/api/feed-manip") @new
external createTuner: array<FeedTuners.tuner> => tuner = "FeedTuner"

@send
external tune: (
  tuner,
  array<Types.item>,
  {dryRun: bool},
) => array<{@as("_feedPost") feedPost: Types.item}> = "tune"

@module("#/lib/async/bundle")
external bundle: ('a => promise<'b>) => 'a => promise<'b> = "bundleAsync"

@set external setSource: (Types.item, sourceReason) => unit = "__source"

let requestWaitMs = 500.0
let postAgeCutoff = 60e3 * 60.0 * 24.0

let makeSource = (getPage: (option<string>, float) => promise<option<Types.page>>, ~capped) => {
  let run = bundle(async ((state: source, limit)) => {
    switch await getPage(state.cursor, limit) {
    | None => state.hasMore = false
    | Some({?cursor, feed}) =>
      state.cursor = cursor
      state.hasMore =
        switch cursor {
        | Some(cursor) if cursor !== "" =>
          let hasMore = !(state.seenCursors->Set.has(cursor))
          state.seenCursors->Set.add(cursor)
          hasMore
        | _ => false
        }
      if feed->Array.length > 0 {
        state.queue = state.queue->Array.concat(feed)
      }
    }
  })
  let fetchFollowing = JsPromise.assimilatedAsync(async input => run(input))
  let fetchCustom = async input =>
    await JsPromise.race([run(input), Timeout.timeout(requestWaitMs)])
  let seenCursors = Set.make()
  let rec state = {
    cursor: None,
    seenCursors,
    queue: [],
    hasMore: true,
    fetchNext: limit => capped ? fetchCustom((state, limit)) : fetchFollowing((state, limit)),
  }
  state
}

let followingSource = (client, feedTuners) => {
  let tuner = createTuner(feedTuners)
  makeSource(async (cursor, limit) => {
    let {?cursor, feed}: Types.timelinePage = await client->Client.call(
      Types.timeline,
      {cursor, limit},
    )
    let slices = tuner->tune(feed, {dryRun: false})
    Some({?cursor, feed: slices->Array.map(slice => slice.feedPost)})
  }, ~capped=false)
}

let customSource = (client, feedUri, userInterests) => {
  let sourceInfo = {tag: #reasonFeedSource, uri: feedUri, href: UrlHelpers.feedUriToHref(feedUri)}
  let minDate = Date.now() - postAgeCutoff
  makeSource(async (cursor, limit) => {
    try {
      let languages = LanguagePreferences.getContentLanguages()->Array.join(",")
      let owned = FeedRequestHeaders.isBlueskyOwnedFeed(feedUri)
      let {?cursor, feed}: Types.page = await client->Client.callWithHeaders(
        Types.customFeedMerge,
        {cursor, limit, feed: feedUri},
        {
          headers: FeedRequestHeaders.requestHeaders(
            feedUri,
            languages,
            owned ? FeedRequestHeaders.Topics(userInterests) : NoTopics,
          ),
        },
      )
      let feed = if JsValue.isTruthy(limit) && feed->Array.length->Int.toFloat > limit {
        JsArray.slice(feed, 0.0, limit)
      } else {
        feed
      }
      let feed =
        feed->Array.filter(post =>
          JsDate.parse(RescriptAtproto.PostView.indexedAt(post.Types.post)) > minDate
        )
      for post of Array.asIterable(feed) {
        setSource(post, sourceInfo)
      }
      Some({?cursor, feed})
    } catch {
    | _ => None
    }
  }, ~capped=true)
}

let ready = (source: source) => source.queue->Array.length
let take = source => JsArray.spliceRemoveAt(source.queue, 0.0, 1.0)

let sampleItem = (state: api, mergeEnabled) => {
  let index = state.itemCursor
  state.itemCursor = index + 1.0
  let candidates = state.customFeeds->Array.filter(source => ready(source) > 0)
  let candidateCount = candidates->Array.length
  let hasFollowsReady = ready(state.following) > 0
  let hasFollows = state.following.hasMore || hasFollowsReady
  let shouldSample =
    mergeEnabled &&
    index >= 15.0 &&
    candidateCount >= 2 &&
    (Float.mod(index, 4.0) === 0.0 || Float.mod(index, 5.0) === 0.0)
  if candidateCount === 0 && !hasFollows {
    []
  } else if shouldSample || !hasFollows {
    let index = state.sampleCursor
    state.sampleCursor = index + 1.0
    take(
      candidates
      ->Array.get(Float.mod(index, candidateCount->Int.toFloat)->Float.toInt)
      ->Option.getOrThrow,
    )
  } else if !hasFollowsReady {
    []
  } else {
    take(state.following)
  }
}

let reset = (state: api, client, feedTuners, feedParams: mergeParams, userInterests) => {
  state.following = followingSource(client, feedTuners)
  state.customFeeds = []
  state.feedCursor = 0.0
  state.itemCursor = 0.0
  state.sampleCursor = 0.0
  state.customFeeds =
    switch feedParams.mergeFeedSources {
    | None => []
    | Some(sources) =>
      sources->Array.map(feedUri => customSource(client, feedUri, userInterests))->Shuffle.make
    }
}

let fetch = async (
  state: api,
  feedParams: mergeParams,
  {cursor, limit}: Types.fetchParams,
): Types.page => {
  if !JsValue.isTruthy(cursor) {
    state.reset()
  }
  if state.following.hasMore && ready(state.following)->Int.toFloat < limit {
    await state.following.fetchNext(60.0)
  }
  let sources = JsArray.slice(state.customFeeds, state.feedCursor, state.feedCursor + 3.0)
  state.feedCursor = state.feedCursor + 3.0
  if state.feedCursor > state.customFeeds->Array.length->Int.toFloat {
    state.feedCursor = 0.0
  }
  let promises = []
  let outOfFollows = !state.following.hasMore && ready(state.following)->Int.toFloat < limit
  let mergeEnabled = feedParams.mergeFeedEnabled === Some(true)
  if mergeEnabled || outOfFollows {
    for source of Array.asIterable(sources) {
      if source.hasMore && ready(source) < 5 {
        promises->Array.push(source.fetchNext(10.0))->ignore
      }
    }
  }
  let _ = await Promise.all(promises)
  let posts = []
  while posts->Array.length->Int.toFloat < limit {
    switch sampleItem(state, mergeEnabled)->Array.get(0) {
    | Some(post) if JsValue.isTruthy(post) => posts->Array.push(post)->ignore
    | _ => break
    }
  }
  let hasMore =
    state.following.hasMore ||
    ready(state.following) > 0 ||
    state.customFeeds->Array.some(source => source.hasMore || ready(source) > 0)
  {cursor: ?(hasMore ? Some(JsValue.toString(state.itemCursor)) : None), feed: posts}
}

let make = ({client, feedParams, feedTuners, ?userInterests}: params): api => {
  let following = followingSource(client, feedTuners)
  let rec state = {
    following,
    customFeeds: [],
    feedCursor: 0.0,
    itemCursor: 0.0,
    sampleCursor: 0.0,
    reset: () => reset(state, client, feedTuners, feedParams, userInterests),
    peekLatest: () => Types.peek(client, Types.timelinePeek, {limit: 1.0}),
    fetch: params => fetch(state, feedParams, params),
  }
  state
}

let \"MergeFeedAPI" = make
