// Both query feeds retain their actual page and slice identities.
type page = V2PostFeedTypes.page
type sliceOverride = {slices: array<FeedPostSelection.t>}

let pagesInSampleOrder = (pages: array<page>) =>
  pages
  ->Array.filter(page => page.source !== Some(#discover))
  ->JsArray.sort((a, b) => a.fetchedAt - b.fetchedAt)

// Murmur3 finalizer: preserve the unsigned 32-bit hash's deterministic jitter.
let gap = (seed, index) => {
  let hash = Int.bitwiseXor(Int.fromFloat(seed), Math.Int.imul(index, 0x9e3779b9))
  let hash = Math.Int.imul(Int.bitwiseXor(hash, Int.shiftRightUnsigned(hash, 16)), 0x85ebca6b)
  let hash = Math.Int.imul(Int.bitwiseXor(hash, Int.shiftRightUnsigned(hash, 13)), 0xc2b2ae35)
  let hash = Int.bitwiseXor(hash, Int.shiftRightUnsigned(hash, 16))
  // The final remainder is unsigned; the compiler removes a zero-bit shift.
  let unsigned = Int.toFloat(hash) + (hash < 0 ? 4_294_967_296. : 0.)
  2 + Int.fromFloat(Float.mod(unsigned, 5.))
}

let postsBeforeSamples = 10

// Assign each batch to the page's original fetch rank, not its current scroll
// position. Do not disturb pages whose own posts need no inserted sample.
let mixSamples = (pages: array<page>, batches) => {
  let ordered = pagesInSampleOrder(pages)
  let seed = ordered->Array.get(0)->Option.map(page => page.fetchedAt)->Option.getOr(0.)
  let mixed = Map.make()
  let seen = Set.make()
  let gaps = ref(0)
  let until = ref(postsBeforeSamples - 2 + gap(seed, gaps.contents))
  for rank in 0 to ordered->Array.length - 1 {
    let page = ordered->Array.getUnsafe(rank)
    for slice of Array.asIterable(page.slices) {
      for item of Array.asIterable(slice.items) {
        seen->Set.add(item.uri)->ignore
      }
    }
    let samples =
      batches
      ->Array.get(rank)
      ->Option.getOr([])
      ->Array.filter(sample => !(seen->Set.has(sample.FeedPostSelection.feedPostUri)))
    let slices = []
    let next = ref(0)
    for slice of Array.asIterable(page.slices) {
      if until.contents === 0 {
        if next.contents < samples->Array.length {
          let sample = samples->Array.getUnsafe(next.contents)
          seen->Set.add(sample.feedPostUri)->ignore
          slices->Array.push(sample)
          next := next.contents + 1
        }
        gaps := gaps.contents + 1
        until := gap(seed, gaps.contents)
      }
      slices->Array.push(slice)
      until := until.contents - 1
    }
    if next.contents !== 0 {
      mixed
      ->Map.set(page, ObjectSpread.copyUpdate(page, (): sliceOverride => {slices: slices}))
      ->ignore
    }
  }
  pages->Array.map(page => mixed->Map.get(page)->Option.getOr(page))
}
