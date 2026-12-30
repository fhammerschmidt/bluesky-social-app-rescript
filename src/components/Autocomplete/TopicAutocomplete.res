module Item = AutocompleteItemTypes

type topic = {
  key: string,
  @as("type") kind: [#topic],
  value: string,
  postCount: float,
  trending: bool,
  startsSection: bool,
  endsSection: bool,
}

// Topic rows have the exact tagged-variant representation. Native concat
// copies the array, letting us preserve row identity without a cast or a map.
@send external concatTopics: (array<Item.t>, array<topic>) => array<Item.t> = "concat"
@module("#/analytics") @scope("Features") external topicsEnable: string = "TopicsEnable"
type topicInput = {value: string}

@module("#/lexicons") @scope(("app", "bsky", "feed", "post", "topic"))
external validTopic: topicInput => bool = "matches"

@module("#/lib/hooks/useDebouncedValue")
external useDebouncedValue: (string, float) => string = "useDebouncedValue"

let useTopicAutocomplete = query => {
  let analytics = PostUi.useAnalytics()
  let q = query->String.trim
  let debounced = useDebouncedValue(q, 250.)
  let (keepPreviousResults, setKeepPreviousResults) = ReactState.useBoolState(false)
  let showTopics =
    PostUi.enabled(PostUi.features(analytics), topicsEnable) &&
    JsValue.isTruthy(q) &&
    validTopic({value: q})
  let queryReady = showTopics && q === debounced
  let results = SearchTopics.useSearchTopicsQuery(
    debounced,
    queryReady,
    Some({limit: 6., keepPreviousResults}),
  )
  if !JsValue.isTruthy(q) && keepPreviousResults {
    setKeepPreviousResults(false)
  } else if queryReady && ReactQuery.observedSuccess(results) && !keepPreviousResults {
    setKeepPreviousResults(true)
  }
  let topics =
    showTopics && (queryReady || keepPreviousResults) && !results.isError
      ? results.data->Nullable.toOption->Option.getOr([])
      : []
  topics->Array.mapWithIndex((topic: SearchTopics.topic, index): topic => {
    kind: #topic,
    key: "topic-" ++ Topics.topicKey(topic.value),
    value: topic.value,
    postCount: topic.postCount,
    trending: false,
    startsSection: index === 0,
    endsSection: index === topics->Array.length - 1,
  })
}

let useSearchAutocomplete = query => {
  let {items} = AutocompleteQuery.useAutocomplete({kind: #profile, query, showSearchFallback: true})
  let topics = useTopicAutocomplete(query)
  if topics->Array.length === 0 {
    items
  } else {
    switch items->Array.get(0) {
    | Some(Search(_) as first) =>
      [first]->concatTopics(topics)->Array.concat(items->Array.slice(~start=1))
    | _ => [Item.Search({key: "search-" ++ query, value: query})]->concatTopics(topics)
    }
  }
}
