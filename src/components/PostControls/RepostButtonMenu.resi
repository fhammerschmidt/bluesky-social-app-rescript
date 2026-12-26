type props = {
  isReposted: bool,
  repostCount?: float,
  onRepost: unit => unit,
  onQuote: unit => unit,
  big?: Null.t<bool>,
  embeddingDisabled: bool,
  longPressToQuote?: bool,
}

let \"RepostButtonMenu": React.component<props>
let make: React.component<props>
