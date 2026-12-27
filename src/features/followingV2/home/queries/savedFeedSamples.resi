type keyParams = {feeds: array<string>, generation: option<float>}
type props = {enabled: bool, pages: option<array<V2PostFeedTypes.page>>}
let \"RQKEY": keyParams => (string, string, keyParams)
let useSavedFeedSamples: props => option<array<array<FeedPostSelection.t>>>
