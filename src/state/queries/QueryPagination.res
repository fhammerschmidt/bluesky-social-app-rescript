// The appview itself fills up to 10 pages. Five client requests preserve the
// existing total budget without unbounded refetching.
let maxAttempts = 5

type fillPage<'item> = {cursor: option<string>, slices: array<{items: array<'item>}>}

// Partial pages share a request budget; reaching a full page resets it.
let hasReachedPageFillLimit = (pages: option<array<fillPage<'item>>>, pageSize: float) => {
  let requests = ref(0)
  let itemCount = ref(0.)
  for page of Array.asIterable(pages->Option.getOr([])) {
    requests := requests.contents + 1
    for slice of Array.asIterable(page.slices) {
      itemCount := itemCount.contents + slice.items->Array.length->Int.toFloat
    }
    if itemCount.contents >= pageSize {
      requests := 0
      itemCount := 0.
    }
  }
  requests.contents >= maxAttempts &&
    JsValue.isTruthy(
      pages->Option.flatMap(pages => JsArray.at(pages, -1))->Option.flatMap(page => page.cursor),
    )
}

type query = {
  data?: {pageParams: array<unknown>},
  isLoading: bool,
  isRefetching: bool,
  isFetchingNextPage: bool,
  hasNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
}

let cursorOf = value => {
  let raw = JsValue.toUnknown(value)
  if JsValue.isTruthy(raw) && typeof(raw) === #object && JsObject.hasProperty(raw, "cursor") {
    JsObject.get(raw, "cursor")
  } else {
    raw
  }
}

let pageParams = (query: query) => query.data->Option.map(data => data.pageParams)

// Fetch just enough to fill half a visible page after client-side filtering.
let useAutoPagination = (query: query, itemCount: float, pageSize: float) => {
  let minItems = Math.ceil(pageSize / 2.0)
  let lastItemCount = React.useRef(0.0)
  let lastPageParams = React.useRef(pageParams(query))
  let wantedItemCount = React.useRef(minItems)
  let attemptCount = React.useRef(0)
  React.useEffect3(() => {
    let current = pageParams(query)
    let previous = lastPageParams.current
    let continued = switch (current, previous) {
    | (Some(current), Some(previous)) =>
      current->Array.length > previous->Array.length &&
        previous->Array.everyWithIndex((param, index) =>
          JsObject.isSame(cursorOf(param), cursorOf(current->Array.getUnsafe(index)))
        )
    | _ => false
    }
    if current !== previous && previous !== None && !continued {
      wantedItemCount.current = minItems
      attemptCount.current = 0
    }
    lastPageParams.current = current
    if itemCount !== lastItemCount.current {
      attemptCount.current = 0
      if itemCount < lastItemCount.current {
        wantedItemCount.current = Math.max(itemCount, minItems)
      }
      lastItemCount.current = itemCount
    }
    if query.isLoading || query.isRefetching {
      wantedItemCount.current = minItems
      attemptCount.current = 0
    } else if query.isFetchingNextPage {
      if itemCount > wantedItemCount.current {
        wantedItemCount.current = itemCount + minItems
      }
    } else if query.hasNextPage {
      if itemCount < wantedItemCount.current {
        let cursor = cursorOf(
          current
          ->Option.flatMap(params => JsArray.at(params, -1))
          ->Option.getOr(JsValue.toUnknown(None)),
        )
        let repeated =
          current
          ->Option.map(params =>
            params
            ->Array.slice(~start=0, ~end=-1)
            ->Array.some(param => JsObject.isSame(cursorOf(param), cursor))
          )
          ->Option.getOr(false)
        if !repeated {
          attemptCount.current = attemptCount.current + 1
          if attemptCount.current < maxAttempts {
            query.fetchNextPage()->ignore
          }
        }
      } else {
        attemptCount.current = 0
      }
    }
    None
  }, (itemCount, minItems, query))
}
