type rankable = {content: AtmosphereContent.content, moderation: ProfileModeration.ui}

type ranked<'item> = {
  item: 'item,
  index: int,
  blurred: bool,
  hasImage: bool,
  knownCount: float,
  totalCount: float,
}

let asNumber = value => value ? 1.0 : 0.0
let compareBlur = (x: ranked<'a>, y) => asNumber(x.blurred) - asNumber(y.blurred)
let compareImage = (x: ranked<'a>, y) => asNumber(y.hasImage) - asNumber(x.hasImage)

let comparePopularity = (x: ranked<'a>, y) => {
  let known = y.knownCount - x.knownCount
  if JsValue.isTruthy(known) {
    known
  } else {
    y.totalCount - x.totalCount
  }
}

let compareRank = (x: ranked<'a>, y, ~lead) => {
  let blur = compareBlur(x, y)
  if JsValue.isTruthy(blur) {
    blur
  } else {
    let next = lead ? compareImage(x, y) : comparePopularity(x, y)
    if JsValue.isTruthy(next) {
      next
    } else {
      let last = lead ? comparePopularity(x, y) : compareImage(x, y)
      JsValue.isTruthy(last) ? last : Int.toFloat(x.index - y.index)
    }
  }
}

// The lead prefers an image; remaining items prefer popularity. Blurred items
// always sink and the original newest-first order breaks any remaining ties.
let sortGroupItemsBy = (items, project, opts) => {
  let ranked = Array.mapWithIndex(items, (item, index) => {
    let {content, moderation} = project(item)
    let blurred = ProfileModeration.blur(moderation)
    let hasImage = ActivityContentFields.hasImage(content, opts)
    let {knownCount, totalCount} = ActivityContentFields.getPopularity(content)
    {item, index, blurred, hasImage, knownCount, totalCount}
  })
  JsArray.sort(ranked, (x, y) => compareRank(x, y, ~lead=true))->ignore
  switch ranked->Array.get(0) {
  | None => []
  | Some(lead) =>
    let rest = ranked->Array.slice(~start=1)
    JsArray.sort(rest, (x, y) => compareRank(x, y, ~lead=false))->ignore
    Array.concat([lead.item], rest->Array.map(x => x.item))
  }
}

let sortGroupItems = (items: array<rankable>, opts) => sortGroupItemsBy(items, x => x, opts)
