type topic = {value: string, postCount: float, postCountWindow: float}

type query = {
  data: Nullable.t<array<topic>>,
  isFetching: bool,
  isError: bool,
  isPending: bool,
  refetch: unit => promise<unknown>,
}

let getRecentTopics: string => array<string>
let useRecentTopic: string => option<topic>
let rememberPublishedTopics: (string, array<string>) => unit
