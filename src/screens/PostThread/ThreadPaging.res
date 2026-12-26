// The thread hook returns an open discriminated SDK/UI union. Only narrow
// a raw row to a component's input after its original discriminant is checked.
type item = {key: string, @as("type") kind: string}
@get external depth: item => float = "depth"
@get external skeletonItem: item => string = "item"
type anchorSelection = {anchor?: item, hasParents: bool}

let selectAnchor = items => {
  let anchor = ref(None)
  let hasParents = ref(false)
  // Native for-of closes a custom iterator when the anchor is reached.
  for item of items {
    if item.kind == "threadPost" && depth(item) == 0.0 {
      anchor := Some(item)
      break
    }
    hasParents := true
  }
  switch anchor.contents {
  | Some(item) => {anchor: item, hasParents: hasParents.contents}
  | None => {hasParents: hasParents.contents}
  }
}

let sliceItems = (
  items,
  deferParents,
  maxParentCount: float,
  maxChildrenCount: float,
  totalParentCount: React.ref<float>,
  totalChildrenCount: React.ref<float>,
) => {
  let results = []
  if JsArray.rawLength(items) == 0.0 {
    results
  } else {
    let childrenCount = ref(0.0)
    let index = ref(0.0)
    while index.contents < JsArray.rawLength(items) {
      let item = JsArray.getAtNumber(items, index.contents)
      let hasDepth = JsObject.hasProperty(item, "depth")
      if hasDepth && depth(item) == 0.0 {
        results->Array.push(item)->ignore
        totalParentCount.current = index.contents
        totalChildrenCount.current = JsArray.rawLength(items) - 1.0 - index.contents
        if !deferParents {
          let start = index.contents - 1.0
          if start >= 0.0 {
            let limit = Math.max(0.0, start - maxParentCount)
            let parentIndex = ref(start)
            // Preserve the original inclusive limit when prepending parents.
            while parentIndex.contents >= limit {
              results->Array.unshift(JsArray.getAtNumber(items, parentIndex.contents))->ignore
              parentIndex := parentIndex.contents - 1.0
            }
          }
        }
      } else if item.kind != "readMoreUp" && !(hasDepth && depth(item) < 0.0) {
        // The original strict > limit deliberately admits one final row.
        if childrenCount.contents > maxChildrenCount {
          break
        }
        results->Array.push(item)->ignore
        childrenCount := childrenCount.contents + 1.0
      }
      index := index.contents + 1.0
    }
    results
  }
}

let deferReplySkeletons = (slices, showReplySkeletons) =>
  showReplySkeletons
    ? slices
    : JsArray.filter(slices, item => !(item.kind == "skeleton" && skeletonItem(item) == "reply"))

let isTombstoneView = slices =>
  JsArray.rawLength(slices) <= 1.0 &&
    Array.every(slices, item =>
      switch item.kind {
      | "threadPostBlocked" | "threadPostNotFound" => true
      | _ => false
      }
    )

let keyExtractor = item => item.key
