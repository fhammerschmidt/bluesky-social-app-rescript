@tag("type")
type item =
  | @as("preview:spacer") Spacer({key: string})
  | @as("preview:loading") Loading({key: string})
  | @as("preview:error") Error({key: string, message: string, error: string})
  | @as("preview:loadMoreError") LoadMoreError({key: string})
  | @as("preview:empty") Empty({key: string})
  | @as("preview:header") Header({key: string, feed: RescriptAtproto.FeedView.t})
  | @as("preview:footer") Footer({key: string})
  | @as("preview:sliceItem")
  SliceItem({
      key: string,
      slice: FeedPostTypes.slice,
      indexInSlice: int,
      feed: RescriptAtproto.FeedView.t,
      showReplyTo: bool,
      hideTopBorder: bool,
    })
  | @as("preview:sliceViewFullThread") ViewFullThread({key: string, uri: string})

type page = {feed: RescriptAtproto.FeedView.t, posts: array<FeedApiTypes.item>}
type result = {query: ReactQuery.infiniteQueryResult<page>, data: array<item>}

let useFeedPreviews: (array<RescriptAtproto.FeedView.t>, option<bool>) => result

let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<RescriptAtproto.PostView.t, unit, unit>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<ProfileModeration.view, unit, unit>

let findPostNumberingInQueryData: (ReactQuery.client, string) => option<FeedSlice.numbering>
