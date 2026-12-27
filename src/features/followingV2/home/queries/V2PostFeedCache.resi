module Types = V2PostFeedTypes
type gap = [#"open" | #filled]
let gapBelow: (array<Types.rawPage>, int) => option<gap>
let findGaps: array<Types.page> => Map.t<int, gap>
let processStartedAt: float
let isRestored: option<float> => bool
type stagedPage = {fetchedAt: float, offered: bool, isFull: bool}
let stagedSince: (array<Types.rawPage>, option<stagedPage>) => option<string>
let isSameFeedItem: (FeedApiTypes.item, option<FeedApiTypes.item>) => bool
let data: (ReactQuery.client, 'key) => option<Types.rawData>
let isReplaced: (ReactQuery.client, 'key, option<Types.rawData>, int) => bool

let commit: (
  ReactQuery.client,
  'key,
  option<Types.rawData>,
  option<Types.rawData> => Types.rawData,
  int,
  option<unit => unit>,
) => promise<bool>
