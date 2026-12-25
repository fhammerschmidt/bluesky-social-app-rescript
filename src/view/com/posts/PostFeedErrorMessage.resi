type knownError = [
  | #Block
  | #FeedgenDoesNotExist
  | #FeedgenMisconfigured
  | #FeedgenBadResponse
  | #FeedgenOffline
  | #FeedgenUnknown
  | #FeedSignedInOnly
  | #FeedTooManyRequests
  | #Unknown
]

type knownErrorConstants = {
  @as("Block") block: knownError,
  @as("FeedgenDoesNotExist") feedgenDoesNotExist: knownError,
  @as("FeedgenMisconfigured") feedgenMisconfigured: knownError,
  @as("FeedgenBadResponse") feedgenBadResponse: knownError,
  @as("FeedgenOffline") feedgenOffline: knownError,
  @as("FeedgenUnknown") feedgenUnknown: knownError,
  @as("FeedSignedInOnly") feedSignedInOnly: knownError,
  @as("FeedTooManyRequests") feedTooManyRequests: knownError,
  @as("Unknown") unknown: knownError,
}

type props = {
  feedDesc: string,
  error?: Bindings.JsPromise.reason,
  onPressTryAgain: unit => unit,
  savedFeedConfig?: RescriptAtproto.SavedFeed.t,
}

let \"KnownError": knownErrorConstants
let \"PostFeedErrorMessage": React.component<props>
let make: React.component<props>
