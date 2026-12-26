type queryOptions = {
  enabled: bool,
  status: [#accepted],
  lockStatus: [#unlocked],
  kind?: [#group],
  limit?: int,
}

type page = {convos: array<DmLexicon.convo>, cursor: Nullable.t<string>}
type queryData = {pages: array<page>}
type queryResult = {data: Nullable.t<queryData>, isLoading: bool}

@module("#/state/queries/messages/list-conversations")
external useListConvosQuery: queryOptions => queryResult = "useListConvosQuery"

@obj
external recentOptions: (
  ~enabled: Nullable.t<bool>,
  ~status: [#accepted],
  ~lockStatus: [#unlocked],
  ~limit: Nullable.t<int>,
) => queryOptions = ""
