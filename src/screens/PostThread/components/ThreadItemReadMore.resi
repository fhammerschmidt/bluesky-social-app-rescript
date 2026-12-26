type item = {
  key: string,
  depth: float,
  href: string,
  moreReplies: float,
  skippedIndentIndices: Set.t<float>,
}

type props = {item: item, view: [#tree | #linear]}
let \"ThreadItemReadMore": React.component<props>
let make: React.component<props>
