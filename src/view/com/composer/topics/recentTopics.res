type topic = {value: string, postCount: float, postCountWindow: float}
type storage
@module("#/storage") external account: storage = "account"
@send external read: (storage, (string, string)) => Nullable.t<array<string>> = "get"
@send external write: (storage, (string, string), array<string>) => unit = "set"

type query = {
  data: Nullable.t<array<topic>>,
  isFetching: bool,
  isError: bool,
  isPending: bool,
  refetch: unit => promise<unknown>,
}

type queryOptions = {limit: float, staleTime: float}

@module("#/state/queries/search-topics")
external useRecentQuery: (string, bool, queryOptions) => query = "useSearchTopicsQuery"

let maxRecentTopics = 3

let getRecentTopics = did =>
  account
  ->read((did, "recentPostTopics"))
  ->Nullable.toOption
  ->Option.getOr([])
  ->Array.slice(~start=0, ~end=maxRecentTopics)

let useRecentTopic = value => {
  let {data, isFetching, isError} = useRecentQuery(value, true, {limit: 100., staleTime: 0.})
  if isFetching || isError {
    None
  } else {
    let key = Topics.topicKey(value)
    data
    ->Nullable.toOption
    ->Option.flatMap(topics => topics->Array.find(topic => Topics.topicKey(topic.value) == key))
  }
}

let rememberPublishedTopics = (did, values) => {
  if values->Array.length > 0 {
    let key = (did, "recentPostTopics")
    let previous = getRecentTopics(did)
    let recent = Map.make()
    [...values, ...previous]->Array.forEach(value => {
      let normalized = Topics.topicKey(value)
      if !(recent->Map.has(normalized)) {
        recent->Map.set(normalized, value)
      }
    })
    account->write(
      key,
      recent
      ->Map.values
      ->IteratorObject.asIterable
      ->Array.fromIterable
      ->Array.slice(~start=0, ~end=maxRecentTopics),
    )
  }
}
