type repliesFilter = [#all | #none | #only]
type mediaFilter = [#all | #media | #video]
type fromFilter = [#anyone | #following | #me]
type filterField = [#authors | #mentions | #domains | #urls | #tags]
type filterMode = [#"include" | #exclude]
let \"FILTER_FIELDS": array<filterField>
let \"HANDLE_FIELDS": Set.t<filterField>
type filter = {id: string, field: filterField, mode: filterMode, value: string}
let makeFilter: (filterField, option<string>, option<filterMode>) => filter

type dialogState = {
  query: string,
  exactPhrase: string,
  negatedWords: string,
  language: string,
  replies: repliesFilter,
  media: mediaFilter,
  following: fromFilter,
  since: string,
  until: string,
  filters: array<filter>,
}

let parseAdvancedSearch: (string, SearchParams.filters) => dialogState

type submitState = {
  query: string,
  exactPhrase: string,
  negatedWords: string,
  language: string,
  replies: repliesFilter,
  media: mediaFilter,
  following: fromFilter,
  dateSince: string,
  dateSinceActive: bool,
  dateUntil: string,
  dateUntilActive: bool,
  filters: array<filter>,
}

type submitted = {q: string, filters: SearchParams.filters}
let serializeAdvancedSearch: submitState => submitted
