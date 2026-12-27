type props = {items: array<FeedPostTypes.item>, sourceContext: VideoFeedSource.t}
let useVideoGridColumns: unit => int
let make: React.component<props>
let \"PostFeedVideoGridRow": React.component<props>

module RowPlaceholder: {
  @react.component
  let make: unit => React.element
}

let \"PostFeedVideoGridRowPlaceholder": React.component<RowPlaceholder.props>
