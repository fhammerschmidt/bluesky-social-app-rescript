type filterKey = [
  | #author
  | #mentions
  | #domain
  | #url
  | #tag
  | #excludeAuthor
  | #excludeMentions
  | #excludeDomain
  | #excludeUrl
  | #excludeTag
  | #lang
  | #since
  | #until
  | #replies
  | #media
  | #video
  | #following
  | #from
]

type filters = dict<string>
let \"FILTER_PARAM_KEYS": array<filterKey>
let readFilter: (filters, filterKey) => Nullable.t<string>
let readSearchFilters: Nullable.t<unknown> => filters
let countActiveFilters: filters => int
let hasActiveFilters: filters => bool
type historyEntry = {q: string, filters: filters}
let serializeHistoryEntry: (string, filters) => string
let parseHistoryEntry: string => historyEntry
let hasPostOnlyFilters: filters => bool
let filtersToRouteParams: filters => dict<option<string>>
let definedFilterParams: filters => dict<string>
let withoutFilterParams: Nullable.t<dict<unknown>> => dict<unknown>

// The API object omits absent properties (not present-but-undefined).
type apiParams = dict<unknown>

type listParamKey = [
  | #authors
  | #mentions
  | #domains
  | #urls
  | #hashtags
  | #excludeAuthors
  | #excludeMentions
  | #excludeDomains
  | #excludeUrls
  | #excludeHashtags
]

type scalarParamKey = [#language | #since | #until]
type flagParamKey = [#hasMedia | #hasVideo | #following | #excludeReplies | #repliesOnly]
let readApiList: (apiParams, listParamKey) => Nullable.t<array<string>>
let readApiScalar: (apiParams, scalarParamKey) => Nullable.t<string>
let readApiFlag: (apiParams, flagParamKey) => Nullable.t<bool>

let filtersToApiParams: filters => apiParams
