module JsValue = Bindings.JsValue
module JsObject = Bindings.JsObject
module Codec = RescriptAtproto.LexJson
@module("#/env") external isNative: bool = "IS_NATIVE"

let followingSnapshotVersion = 1
let followingSnapshotMaxPages = 3
let followingSnapshotMaxBytes = 1024 * 1024

let followingSnapshotQueryKey: (string, string, dict<unknown>) = (
  "post-feed",
  "v2|following",
  dict{},
)

let followingSnapshotQueryHash = Bindings.QueryKey.hash(followingSnapshotQueryKey)
let restoreEnabled = true

type queryHash = {queryHash: string}

let isFollowingSnapshotQuery = (query: queryHash) =>
  isNative && query.queryHash == followingSnapshotQueryHash

type postRecord = {createdAt: unknown}
type post = {indexedAt: string, record: postRecord}
type reason = {indexedAt: unknown}
type feedItem = {post: post, reason: Nullable.t<reason>}

type page<'a> = {
  cursor: option<string>,
  startCursor: option<string>,
  since: option<string>,
  source: option<string>,
  feed: array<'a>,
  fetchedAt: float,
}

type pageParam = {cursor: string, source?: string}
type data = {pages: array<page<feedItem>>, pageParams: array<Nullable.t<pageParam>>}
type snapshot = {version: int, pages: array<page<JSON.t>>, pageParams: array<Nullable.t<pageParam>>}
type persistedClient

let undef = JsValue.toUnknown(Nullable.undefined)
let nullValue = JsValue.toUnknown(Nullable.null)
let isRecord = value => typeof(value) == #object && value !== nullValue && !JsObject.isArray(value)
let get = JsObject.get
let getOptional = (value, key) => value === undef || value === nullValue ? undef : get(value, key)
// Representation-only views. The unknown snapshot is narrowed only after the
// original shape and size checks, and lex feed items are the same already
// parsed cache entries as in the TypeScript implementation.
external arrayView: unknown => array<unknown> = "%identity"
external stringView: unknown => string = "%identity"
external snapshotView: unknown => snapshot = "%identity"
external dataView: unknown => data = "%identity"
external decodedFeed: array<Codec.value> => array<feedItem> = "%identity"
external objectView: 'a => dict<unknown> = "%identity"
external closeObject: dict<unknown> => 'a = "%identity"
@get_index external pageAt: (array<page<'a>>, int) => Nullable.t<page<'a>> = ""

let isFollowingPage = page => {
  isRecord(page) &&
  get(page, "source") === undef &&
  (get(page, "cursor") === undef || typeof(get(page, "cursor")) == #string) &&
  (get(page, "startCursor") === undef || typeof(get(page, "startCursor")) == #string) &&
  (get(page, "since") === undef || typeof(get(page, "since")) == #string) &&
  typeof(get(page, "fetchedAt")) == #number &&
  JsObject.isArray(get(page, "feed"))
}

let isValidFollowingSnapshot = value => {
  if !isRecord(value) || get(value, "version") !== JsValue.toUnknown(followingSnapshotVersion) {
    false
  } else {
    let rawPages = get(value, "pages")
    let rawParams = get(value, "pageParams")
    if !JsObject.isArray(rawPages) || !JsObject.isArray(rawParams) {
      false
    } else {
      let pages = arrayView(rawPages)
      let pageParams = arrayView(rawParams)
      if (
        pages->Array.length == 0 ||
        pages->Array.length > followingSnapshotMaxPages ||
        pages->Array.length != pageParams->Array.length ||
        !(pages->Array.every(isFollowingPage)) ||
        !JsValue.isTruthy(get(pages->Array.getUnsafe(0), "startCursor"))
      ) {
        false
      } else {
        let isAligned = pageParams->Array.everyWithIndex((param, i) =>
          if i == 0 {
            param === undef || param === nullValue
          } else {
            isRecord(param) &&
            get(param, "source") === undef &&
            typeof(get(param, "cursor")) == #string &&
            get(param, "cursor") === get(pages->Array.getUnsafe(i - 1), "cursor")
          }
        )
        isAligned && Codec.utf8Len(JsObject.stringify(value)) <= followingSnapshotMaxBytes
      }
    }
  }
}

let toSnapshotPage = (page: page<feedItem>): page<JSON.t> =>
  closeObject(dict{...objectView(page), "feed": JsValue.toUnknown(Codec.lexToJsonArray(page.feed))})

let isGapped = (page: page<'a>) => page.since !== None && page.cursor !== page.since

let feedSortTime = (item: feedItem) => {
  switch item.reason {
  | Nullable.Value(reason) if typeof(reason.indexedAt) == #string =>
    Bindings.DateParsing.parse(stringView(reason.indexedAt))
  | _ =>
    let indexedAt = Bindings.DateParsing.parse(item.post.indexedAt)
    let createdAt = item.post.record.createdAt
    let created =
      typeof(createdAt) == #string
        ? Bindings.DateParsing.parse(stringView(createdAt))
        : Float.Constants.nan
    Float.isNaN(created) ? indexedAt : Math.min(created, indexedAt)
  }
}

let carryBoundary = (upper: page<feedItem>, lower: page<feedItem>): Nullable.t<page<feedItem>> => {
  let isExhausted = upper.since !== None && upper.cursor === upper.since
  if !isExhausted || lower.feed->Array.length == 0 {
    Nullable.make(upper)
  } else if upper.since !== lower.startCursor {
    Nullable.undefined
  } else {
    let boundary = feedSortTime(lower.feed->Array.getUnsafe(0))
    let end_ = ref(1)
    while (
      end_.contents < lower.feed->Array.length &&
        feedSortTime(lower.feed->Array.getUnsafe(end_.contents)) == boundary
    ) {
      end_ := end_.contents + 1
    }
    Nullable.make(
      closeObject(
        dict{
          ...objectView(upper),
          "feed": JsValue.toUnknown(
            [...upper.feed, ...lower.feed->Array.slice(~start=0, ~end=end_.contents)],
          ),
        },
      ),
    )
  }
}

let selectFollowingSnapshot = (data: data) => {
  let discover = data.pages->Array.findIndex(page => page.source === Some("discover"))
  let gap = data.pages->Array.findIndex(isGapped)
  let pageCount = data.pages->Array.length
  let count = min(
    followingSnapshotMaxPages,
    min(discover == -1 ? pageCount : discover, gap == -1 ? pageCount : gap + 1),
  )
  let pages = data.pages->Array.slice(~start=0, ~end=count)->Array.map(toSnapshotPage)
  let result = ref(Nullable.undefined)
  for kept in count downto 1 {
    let bottom = data.pages->Array.getUnsafe(kept - 1)
    let carried = switch data.pages->pageAt(kept) {
    | Nullable.Value(below) if JsValue.isTruthy(below) => carryBoundary(bottom, below)
    | _ => Nullable.make(bottom)
    }
    switch carried {
    | Nullable.Value(carried) if JsValue.isTruthy(carried) =>
      let snapshot = {
        version: followingSnapshotVersion,
        pages: [
          ...pages->Array.slice(~start=0, ~end=kept - 1),
          carried === bottom ? pages->Array.getUnsafe(kept - 1) : toSnapshotPage(carried),
        ],
        pageParams: data.pageParams->Array.slice(~start=0, ~end=kept),
      }
      if isValidFollowingSnapshot(JsValue.toUnknown(snapshot)) {
        result := Nullable.make(snapshot)
        break
      }
    | _ => ()
    }
  }
  result.contents
}

let readFollowingSnapshot = value => {
  if !isValidFollowingSnapshot(value) {
    Nullable.undefined
  } else {
    let snapshot = snapshotView(value)
    Nullable.make({
      pages: snapshot.pages->Array.map(page =>
        closeObject(
          dict{
            ...objectView(page),
            "feed": JsValue.toUnknown(decodedFeed(Codec.jsonToLexArray(page.feed))),
          },
        )
      ),
      pageParams: snapshot.pageParams->Array.map(param =>
        switch param {
        | Nullable.Null => Nullable.undefined
        | _ => param
        }
      ),
    })
  }
}

let replaceFollowingData = (client: Nullable.t<persistedClient>, replace) => {
  let clientValue = JsValue.toUnknown(client)
  let queriesValue = getOptional(getOptional(clientValue, "clientState"), "queries")
  if !JsObject.isArray(queriesValue) {
    client
  } else {
    let index =
      arrayView(queriesValue)->Array.findIndex(query =>
        isRecord(query) && get(query, "queryHash") === JsValue.toUnknown(followingSnapshotQueryHash)
      )
    if index == -1 {
      client
    } else {
      let query = get(get(clientValue, "clientState"), "queries")->arrayView->Array.getUnsafe(index)
      let data = try replace(get(query, "state")) catch {
      | _ => undef
      }
      closeObject(
        dict{
          ...objectView(client),
          "clientState": JsValue.toUnknown(
            dict{
              ...objectView(get(clientValue, "clientState")),
              "queries": JsValue.toUnknown(
                if data === undef {
                  get(get(clientValue, "clientState"), "queries")
                  ->arrayView
                  ->Array.filterWithIndex((_, i) => i != index)
                } else {
                  get(get(clientValue, "clientState"), "queries")
                  ->arrayView
                  ->Array.mapWithIndex((q, i) =>
                    i == index
                      ? JsValue.toUnknown(
                          dict{
                            ...objectView(query),
                            "state": JsValue.toUnknown(
                              dict{...objectView(get(query, "state")), "data": data},
                            ),
                          },
                        )
                      : q
                  )
                },
              ),
            },
          ),
        },
      )
    }
  }
}

let saveFollowingSnapshot = client =>
  replaceFollowingData(client, state =>
    JsValue.toUnknown(selectFollowingSnapshot(dataView(getOptional(state, "data"))))
  )

type restoreOptions = {restore: option<bool>}

let loadFollowingSnapshot = (client, options) => {
  let restore = switch options {
  | Some(options) => options.restore->Option.getOr(restoreEnabled)
  | None => restoreEnabled
  }
  replaceFollowingData(client, state =>
    restore && !JsValue.isTruthy(getOptional(state, "isInvalidated"))
      ? JsValue.toUnknown(readFollowingSnapshot(getOptional(state, "data")))
      : undef
  )
}
