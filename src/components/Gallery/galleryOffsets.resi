let \"ITEM_GAP": float
let getOffsetForIndex: (Map.t<float, float>, float) => float
let getIndexForOffset: (Map.t<float, float>, float, float) => float
let getTotalWidth: (Map.t<float, float>, float) => float
let getMaxOffset: (Map.t<float, float>, float, float) => float

type revealProps = {
  itemWidths: Map.t<float, float>,
  itemCount: float,
  index: float,
  viewportWidth: float,
  currentOffset: float,
}

let getRevealOffset: revealProps => float
