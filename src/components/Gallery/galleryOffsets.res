// All offsets retain JS number semantics, including fractional widths.
let \"ITEM_GAP" = 8.

let getOffsetForIndex = (itemWidths, index) => {
  let offset = ref(0.)
  let i = ref(0.)
  while i.contents < index {
    offset :=
      offset.contents +
      (Bindings.JsMap.getOptional(itemWidths, i.contents)->Option.getOr(0.) +
      \"ITEM_GAP")
    i := i.contents + 1.
  }
  offset.contents
}

/** The first item that is still more than halfway in view. */
let getIndexForOffset = (itemWidths, offset, itemCount) => {
  let accumulated = ref(0.)
  let i = ref(0.)
  let found = ref(None)
  while i.contents < itemCount {
    let w = Bindings.JsMap.getOptional(itemWidths, i.contents)->Option.getOr(0.) + \"ITEM_GAP"
    if offset < accumulated.contents + w / 2. {
      found := Some(i.contents)
      break
    }
    accumulated := accumulated.contents + w
    i := i.contents + 1.
  }
  switch found.contents {
  | Some(index) => index
  | None => Math.max(0., itemCount - 1.)
  }
}

let getTotalWidth = (itemWidths, itemCount) =>
  if itemCount <= 0. {
    0.
  } else {
    getOffsetForIndex(itemWidths, itemCount - 1.) +
    Bindings.JsMap.getOptional(itemWidths, itemCount - 1.)->Option.getOr(0.)
  }

let getMaxOffset = (itemWidths, itemCount, viewportWidth) =>
  Math.max(0., getTotalWidth(itemWidths, itemCount) - viewportWidth)

type revealProps = {
  itemWidths: Map.t<float, float>,
  itemCount: float,
  index: float,
  viewportWidth: float,
  currentOffset: float,
}

@get external widthsValue: revealProps => Map.t<float, float> = "itemWidths"
@get external countValue: revealProps => float = "itemCount"
@get external indexValue: revealProps => float = "index"
@get external viewportValue: revealProps => float = "viewportWidth"
@get external offsetValue: revealProps => float = "currentOffset"

let getRevealOffset = props => {
  let itemWidths = widthsValue(props)
  let itemCount = countValue(props)
  let index = indexValue(props)
  let viewportWidth = viewportValue(props)
  let currentOffset = offsetValue(props)
  if !Bindings.JsValue.isInteger(index) || index < 0. || index >= itemCount {
    currentOffset
  } else {
    let itemWidth = Bindings.JsMap.getOptional(itemWidths, index)->Option.getOr(0.)
    let start = getOffsetForIndex(itemWidths, index)
    let end = start + itemWidth - viewportWidth
    let next = if itemWidth > viewportWidth || currentOffset > start {
      start
    } else if currentOffset < end {
      end
    } else {
      currentOffset
    }
    Math.max(0., Math.min(next, getMaxOffset(itemWidths, itemCount, viewportWidth)))
  }
}
