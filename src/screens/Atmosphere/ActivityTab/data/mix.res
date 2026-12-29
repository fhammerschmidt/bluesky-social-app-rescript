module Types = ActivityRowTypes

type input = {
  activityPages: array<array<Types.row>>,
  recommendations: array<Types.recommendedItem>,
  interstitials?: array<Types.interstitial>,
  isLastPage: bool,
  random: unit => float,
}

type output = {pages: array<array<Types.feedRow>>, recommendedItems: array<Types.recommendedItem>}

// Count distinct actors through a whole page before deciding its first gap.
// A gap already underway retains its length when more pages arrive.
let mixActivityFeed = (
  {activityPages, recommendations, ?interstitials, isLastPage, random}: input,
): output => {
  let interstitials = interstitials->Option.getOr([])
  let shownUris = Set.make()
  let recommendedItems = []
  let nextRecommendation = ref(0)
  let nextInterstitial = ref(0)
  let interstitialsDue = ref(0)
  let activitySinceRecommendation = ref(0)
  let rowCount = ref(0)
  let actors = Set.make()
  let nextGap = () => {
    let count = Set.size(actors)
    let (min, max) = if count <= 3 {
      (1, 3)
    } else if count <= 10 {
      (3, 6)
    } else {
      (8, 12)
    }
    min + Int.fromFloat(Math.floor(random() * Int.toFloat(max - min + 1)))
  }
  let recommendationGap = ref(None)
  let takeRecommendation = () => {
    let found = ref(None)
    while (
      nextRecommendation.contents < Array.length(recommendations) && Option.isNone(found.contents)
    ) {
      let item = recommendations[nextRecommendation.contents]->Option.getOrThrow
      nextRecommendation := nextRecommendation.contents + 1
      if !Set.has(shownUris, Types.contentUri(item.content)) {
        found := Some(item)
      }
    }
    found.contents
  }
  let pages = Array.mapWithIndex(activityPages, (activityRows, pageIndex) => {
    for row of Array.asIterable(activityRows) {
      switch row {
      | Types.Card({content, actors: rowActors}) =>
        Set.add(shownUris, Types.contentUri(content))->ignore
        for actor of Array.asIterable(rowActors) {
          Set.add(actors, ProfileModeration.did(actor))->ignore
        }
      | Warning(_) => ()
      }
    }
    if Option.isNone(recommendationGap.contents) {
      recommendationGap := Some(nextGap())
    }
    let rows = []
    // Headers do not count as content, and interstitials wait until after an
    // activity row rather than directly following a mixed recommendation.
    let push = (row: Types.feedRow) => {
      Array.push(rows, row)->ignore
      rowCount := rowCount.contents + 1
      let slot = rowCount.contents - 2
      if slot >= 0 && Int.mod(slot, 15) === 0 {
        interstitialsDue := interstitialsDue.contents + 1
      }
      let isMixed = switch row {
      | Types.Recommended({eyebrow: true}) => true
      | _ => false
      }
      if (
        nextInterstitial.contents < interstitialsDue.contents &&
        nextInterstitial.contents < Array.length(interstitials) &&
        !isMixed
      ) {
        let interstitial = interstitials[nextInterstitial.contents]->Option.getOrThrow
        nextInterstitial := nextInterstitial.contents + 1
        Array.push(
          rows,
          Types.Interstitial({key: "interstitial:" ++ interstitial.key, interstitial}),
        )->ignore
      }
    }
    let pushRecommendation = (item: Types.recommendedItem, eyebrow) => {
      push(
        Types.Recommended({
          key: `recommended:${item.reqId}:${Types.contentUri(item.content)}`,
          item,
          recommendationPosition: Array.length(recommendedItems),
          eyebrow,
        }),
      )
      Array.push(recommendedItems, item)->ignore
    }
    for row of Array.asIterable(activityRows) {
      push(Types.Activity({key: "activity:" ++ Types.key(row), row}))
      activitySinceRecommendation := activitySinceRecommendation.contents + 1
      let followsInterstitial = switch JsArray.at(rows, -1) {
      | Some(Types.Interstitial(_)) => true
      | _ => false
      }
      if (
        activitySinceRecommendation.contents >= Option.getOrThrow(recommendationGap.contents) &&
          !followsInterstitial
      ) {
        takeRecommendation()->Option.forEach(item => pushRecommendation(item, true))
        activitySinceRecommendation := 0
        recommendationGap := Some(nextGap())
      }
    }
    if isLastPage && pageIndex === Array.length(activityPages) - 1 {
      let item = ref(takeRecommendation())
      if Option.isSome(item.contents) {
        Array.push(
          rows,
          Types.RecommendedHeader({key: "recommendedHeader", caughtUp: rowCount.contents > 0}),
        )->ignore
      }
      while Option.isSome(item.contents) {
        pushRecommendation(Option.getOrThrow(item.contents), false)
        item := takeRecommendation()
      }
    }
    rows
  })
  {pages, recommendedItems}
}

// Mulberry32. Convert the final signed hash to the same unsigned 32-bit
// float as JS >>> 0; never depend on a zero-bit integer shift.
let seededRandom = seed => {
  let state = ref(0)
  for i in 0 to String.length(seed) - 1 {
    let hash = Math.Int.imul(
      Int.bitwiseXor(state.contents, String.charCodeAtUnsafe(seed, i)),
      0x5bd1e995,
    )
    state := Int.bitwiseXor(hash, Int.shiftRightUnsigned(hash, 15))
  }
  () => {
    state := state.contents + 0x6d2b79f5
    let x = state.contents
    let hash = Math.Int.imul(Int.bitwiseXor(x, Int.shiftRightUnsigned(x, 15)), Int.bitwiseOr(1, x))
    let hash = Int.bitwiseXor(
      hash +
      Math.Int.imul(Int.bitwiseXor(hash, Int.shiftRightUnsigned(hash, 7)), Int.bitwiseOr(61, hash)),
      hash,
    )
    let hash = Int.bitwiseXor(hash, Int.shiftRightUnsigned(hash, 14))
    (Int.toFloat(hash) + (hash < 0 ? 4_294_967_296.0 : 0.0)) / 4_294_967_296.0
  }
}
