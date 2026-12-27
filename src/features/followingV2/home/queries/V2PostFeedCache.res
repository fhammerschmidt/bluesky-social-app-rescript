module Types = V2PostFeedTypes

type gap = [#"open" | #filled]

let gapBelow = (pages: array<Types.rawPage>, index) =>
  switch (pages->Array.get(index), pages->Array.get(index + 1)) {
  | (Some(page), Some(below))
    if page.since !== None && page.cursor !== None && page.cursor !== page.since =>
    Some(below.startCursor === page.since ? #"open" : #filled)
  | _ => None
  }

let findGaps = (pages: array<Types.page>) => {
  let gaps = Map.make()
  let belowOpen = ref(false)
  for index in 0 to pages->Array.length - 1 {
    let page = pages->Array.getUnsafe(index)
    if page.slices->Array.length > 0 {
      belowOpen := false
    }
    switch pages->Array.get(index + 1) {
    | Some(below) if page.since !== None && page.cursor !== None && page.cursor !== page.since =>
      let gap = below.startCursor === page.since ? #"open" : #filled
      if gap !== #"open" || !belowOpen.contents {
        gaps->Map.set(index, gap)->ignore
        belowOpen := gap === #"open"
      }
    | _ => ()
    }
  }
  gaps
}

let processStartedAt = Date.now()

let isRestored = fetchedAt =>
  switch fetchedAt {
  | Some(fetchedAt) => fetchedAt < processStartedAt
  | None => false
  }

type stagedPage = {fetchedAt: float, offered: bool, isFull: bool}

let stagedSince = (pages: array<Types.rawPage>, staged: option<stagedPage>) =>
  switch (staged, pages->Array.get(0)) {
  | (Some(staged), Some(top)) if staged.fetchedAt === top.fetchedAt =>
    let belowStart = pages->Array.get(1)->Option.flatMap(below => below.startCursor)
    belowStart === top.since ? top.since : None
  | _ => None
  }

@get external reasonIndexedAt: FeedApiTypes.reason => Nullable.t<string> = "indexedAt"

let reasonTime = (item: FeedApiTypes.item) =>
  switch item.reason {
  | Some(reason) if JsValue.isTruthy(reason) && JsObject.hasProperty(reason, "indexedAt") =>
    reasonIndexedAt(reason)
  | _ => Nullable.null
  }

let isSameFeedItem = (left: FeedApiTypes.item, right: option<FeedApiTypes.item>) =>
  switch right {
  | Some(right) =>
    RescriptAtproto.PostView.uri(left.post) === RescriptAtproto.PostView.uri(right.post) &&
      reasonTime(left) === reasonTime(right)
  | None => false
  }

let data = (client, key): option<Types.rawData> =>
  ReactQuery.getQueryData(client, key)->Nullable.toOption

let isReplaced = (client, key, before, count) => {
  let pages = data(client, key)->Option.map(data => data.pages)
  let previous = before->Option.map((data: Types.rawData) => data.pages)
  let replaced = ref(false)
  for index in 0 to count - 1 {
    if (
      pages->Option.flatMap(pages => pages->Array.get(index)) !==
        previous->Option.flatMap(pages => pages->Array.get(index))
    ) {
      replaced := true
      break
    }
  }
  replaced.contents
}

// Compare and swap only the required top pages; allow additional pages loaded
// below them, but cancel any in-flight pagination before writing.
let commit = async (client, key, before, next, dependsOn, onWritten) => {
  let state = ReactQuery.FetchState.get(client, key)
  let isFetchingTop =
    state->Option.map(state => state.fetchStatus) !== Some(#idle) &&
      !(
        state
        ->Option.flatMap(state => state.fetchMeta->Nullable.toOption)
        ->Option.flatMap(meta => meta.fetchMore)
        ->JsValue.isTruthy
      )
  if isReplaced(client, key, before, dependsOn) || isFetchingTop {
    false
  } else {
    await ReactQuery.FetchState.cancelExact(client, {queryKey: key, exact: true})
    if (
      isReplaced(client, key, before, dependsOn) ||
      ReactQuery.FetchState.get(client, key)->Option.map(state => state.fetchStatus) !== Some(#idle)
    ) {
      false
    } else {
      ReactQuery.updateQueryData(client, key, old =>
        Nullable.make(next(old->Nullable.toOption))
      )->ignore
      onWritten->Option.forEach(f => f())
      true
    }
  }
}
