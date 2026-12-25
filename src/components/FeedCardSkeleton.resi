type props = {
  index?: int,
  style?: NativeStyle.t,
  showDescription?: bool,
  showTopBorder?: Nullable.t<bool>,
}

let make: React.component<props>
let \"FeedCardSkeleton": React.component<props>
type listProps = {}
let \"FeedCardListSkeleton": React.component<listProps>

module List: {
  let make: React.component<listProps>
}
