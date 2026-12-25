module SavedFeed = RescriptAtproto.SavedFeed

@tag("type")
type slice =
  | @as("error") Error({key: string, error: string})
  | @as("savedFeedsHeader") SavedFeedsHeader({key: string})
  | @as("savedFeedPlaceholder") SavedFeedPlaceholder({key: string})
  | @as("savedFeedNoResults") SavedFeedNoResults({key: string})
  | @as("savedFeed") SavedFeed({key: string, savedFeed: FeedQueries.savedFeedItem})
  | @as("savedFeedsLoadMore") SavedFeedsLoadMore({key: string})
  | @as("popularFeedsHeader") PopularFeedsHeader({key: string})
  | @as("popularFeedsLoading") PopularFeedsLoading({key: string})
  | @as("popularFeedsNoResults") PopularFeedsNoResults({key: string})
  | @as("popularFeed") PopularFeed({key: string, feedUri: string, feed: RescriptAtproto.FeedView.t})
  | @as("popularFeedsLoadingMore") PopularFeedsLoadingMore({key: string})
  | @as("noFollowingFeed") NoFollowingFeed({key: string})

type input = {
  hasSession: bool,
  savedFeeds: Nullable.t<FeedQueries.savedResult>,
  isSavedFeedsPlaceholder: bool,
  savedFeedsError: Nullable.t<unknown>,
  popularFeeds: Nullable.t<Bindings.ReactQuery.infiniteData<FeedQueries.popularPage>>,
  isPopularFeedsFetching: bool,
  popularFeedsError: Nullable.t<unknown>,
  isPopularFeedsFetchingNextPage: bool,
  searchResults: Nullable.t<array<RescriptAtproto.FeedView.t>>,
  isSearchPending: bool,
  searchError: Nullable.t<unknown>,
  isUserSearching: bool,
}

type savedPhase =
  | SavedError(unknown)
  | Placeholder(int)
  | SavedItems(FeedQueries.savedResult)
  | NoSavedItems

type discoverPhase =
  | DiscoverError(string)
  | Loading
  | Empty
  | SearchResults(array<RescriptAtproto.FeedView.t>)
  | PopularPages(array<FeedQueries.popularPage>)

@get external itemKind: FeedQueries.savedFeedItem => string = "type"
@get external config: FeedQueries.savedFeedItem => SavedFeed.t = "config"
type reference
@get external view: FeedQueries.savedFeedItem => Nullable.t<reference> = "view"
@get external referenceUri: reference => Nullable.t<string> = "uri"

@get
external maybeFeeds: FeedQueries.savedResult => Nullable.t<array<FeedQueries.savedFeedItem>> =
  "feeds"

@get external observedFeeds: FeedQueries.savedResult => array<FeedQueries.savedFeedItem> = "feeds"
@get external observedCount: FeedQueries.savedResult => int = "count"

@get
external maybePages: Bindings.ReactQuery.infiniteData<FeedQueries.popularPage> => Nullable.t<
  array<FeedQueries.popularPage>,
> = "pages"

@module("#/lib/strings/errors") external cleanError: Nullable.t<string> => string = "cleanError"

let savedPhase = (savedFeeds, placeholder, error) =>
  if Bindings.JsValue.isTruthy(error) {
    SavedError(Nullable.getUnsafe(error))
  } else {
    switch savedFeeds {
    | Nullable.Value(data)
      if placeholder && !Bindings.JsValue.isTruthy(Array.length(observedFeeds(data))) =>
      Placeholder(observedCount(data) == 0 ? 8 : observedCount(data))
    | Nullable.Value(data) =>
      switch maybeFeeds(data) {
      | Value(feeds) if Bindings.JsValue.isTruthy(Array.length(feeds)) => SavedItems(data)
      | _ => NoSavedItems
      }
    | _ => placeholder ? Placeholder(8) : NoSavedItems
    }
  }

let optionalErrorString = (error: Nullable.t<unknown>) =>
  switch error {
  | Nullable.Value(error) => Bindings.JsValue.methodToStringNullable(error)
  | _ => Nullable.undefined
  }

let discoverPhase = input => {
  if (
    Bindings.JsValue.isTruthy(input.popularFeedsError) ||
    Bindings.JsValue.isTruthy(input.searchError)
  ) {
    let message = switch optionalErrorString(input.popularFeedsError) {
    | Nullable.Value(text) => text
    | _ => optionalErrorString(input.searchError)->Nullable.toOption->Option.getOr("")
    }
    DiscoverError(cleanError(Nullable.make(message)))
  } else if input.isUserSearching {
    if input.isSearchPending {
      Loading
    } else {
      switch input.searchResults {
      | Nullable.Value(results) if Array.length(results) > 0 => SearchResults(results)
      | Value(_) => Empty
      | _ => Loading
      }
    }
  } else {
    let readPages = () =>
      switch input.popularFeeds {
      | Nullable.Value(data) => maybePages(data)
      | _ => Nullable.undefined
      }
    if input.isPopularFeedsFetching && !Bindings.JsValue.isTruthy(readPages()) {
      Loading
    } else if !Bindings.JsValue.isTruthy(readPages()) {
      Empty
    } else {
      let pages = readPages()
      PopularPages(Bindings.JsValue.isTruthy(pages) ? Nullable.getUnsafe(pages) : [])
    }
  }
}

let savedSlice = savedFeed => {
  let uri = switch view(savedFeed) {
  | Nullable.Value(ref) => referenceUri(ref)
  | _ => Nullable.undefined
  }
  SavedFeed({
    key: `savedFeed:${Bindings.JsValue.toString(uri)}:${SavedFeed.id(config(savedFeed))}`,
    savedFeed,
  })
}

let popularSlice = feed => PopularFeed({
  key: `popularFeed:${RescriptAtproto.FeedView.uri(feed)}`,
  feedUri: RescriptAtproto.FeedView.uri(feed),
  feed,
})

let build = input => {
  let slices = []
  let hasActualSavedCount = if input.isSavedFeedsPlaceholder {
    switch input.savedFeeds {
    | Nullable.Value(data) => observedCount(data) > 0
    | _ => false
    }
  } else {
    true
  }
  if input.hasSession {
    slices->Array.push(SavedFeedsHeader({key: "savedFeedsHeader"}))->ignore
    switch savedPhase(input.savedFeeds, input.isSavedFeedsPlaceholder, input.savedFeedsError) {
    | SavedError(error) =>
      slices
      ->Array.push(
        Error({
          key: "savedFeedsError",
          error: cleanError(Bindings.JsValue.methodToStringNullable(error)),
        }),
      )
      ->ignore
    | Placeholder(count) =>
      let blanks = Bindings.JsArray.newSparse(count)
      blanks->Array.fill(0)
      blanks->Array.forEachWithIndex((_, i) =>
        slices
        ->Array.push(SavedFeedPlaceholder({key: `savedFeedPlaceholder${Int.toString(i)}`}))
        ->ignore
      )
    | SavedItems(data) =>
      let noFollowing = observedFeeds(data)->Array.every(item => itemKind(item) !== "timeline")
      let pinned =
        observedFeeds(data)
        ->Array.filter(item => Bindings.JsValue.isTruthy(SavedFeed.pinned(config(item))))
        ->Array.map(savedSlice)
      let unpinned =
        observedFeeds(data)
        ->Array.filter(item => !Bindings.JsValue.isTruthy(SavedFeed.pinned(config(item))))
        ->Array.map(savedSlice)
      for slice of Array.asIterable(pinned) {
        slices->Array.push(slice)->ignore
      }
      for slice of Array.asIterable(unpinned) {
        slices->Array.push(slice)->ignore
      }
      if noFollowing {
        slices->Array.push(NoFollowingFeed({key: "noFollowingFeed"}))->ignore
      }
    | NoSavedItems => slices->Array.push(SavedFeedNoResults({key: "savedFeedNoResults"}))->ignore
    }
  }
  if !input.hasSession || hasActualSavedCount {
    slices->Array.push(PopularFeedsHeader({key: "popularFeedsHeader"}))->ignore
    switch discoverPhase(input) {
    | DiscoverError(error) => slices->Array.push(Error({key: "popularFeedsError", error}))->ignore
    | Loading => slices->Array.push(PopularFeedsLoading({key: "popularFeedsLoading"}))->ignore
    | Empty => slices->Array.push(PopularFeedsNoResults({key: "popularFeedsNoResults"}))->ignore
    | SearchResults(results) =>
      for slice of results->Array.map(popularSlice)->Array.asIterable {
        slices->Array.push(slice)->ignore
      }
    | PopularPages(pages) =>
      for page of Array.asIterable(pages) {
        for slice of FeedQueries.pageFeeds(page)->Array.map(popularSlice)->Array.asIterable {
          slices->Array.push(slice)->ignore
        }
      }
      if input.isPopularFeedsFetchingNextPage {
        slices->Array.push(PopularFeedsLoadingMore({key: "popularFeedsLoadingMore"}))->ignore
      }
    }
  }
  slices
}

@get external key: slice => string = "key"
