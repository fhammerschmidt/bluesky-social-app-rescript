type author = {did: string, avatar?: string}
type offer = {keys: array<string>, count: int, authors: array<author>}
type liveOffer = {topKey: option<string>, authors: array<author>}
type page = V2PostFeedTypes.page
type row = PostFeedRows.row

type props = {
  enabled: bool,
  isActive: bool,
  staged: option<V2PostFeedCache.stagedPage>,
  rows: array<row>,
  pages: option<array<page>>,
  offsetY: Reanimated.sharedValue<float>,
  scrollToTop: unit => unit,
  onRead: unit => unit,
}

type result = {visible: bool, count: int, authors: array<author>, onPress: unit => unit}
let getPrependOffer: (array<row>, page) => option<offer>
let livePrependOffer: (offer, array<row>) => liveOffer
let usePrependPill: props => result
