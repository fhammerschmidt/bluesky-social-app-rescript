type page = {
  posts: array<RescriptAtproto.PostView.t>,
  cursor?: string,
  hitsTotal?: float,
  detectedQueryLanguages?: array<string>,
}

type keyInput = {query: string, sort?: string, filters?: SearchParams.filters, topic?: string}
type sort = [#top | #latest]

type options = {
  query: string,
  sort?: sort,
  enabled?: bool,
  filters?: SearchParams.filters,
  topic?: string,
}

let searchPostsV2QueryKey: keyInput => (
  string,
  string,
  option<string>,
  option<SearchParams.filters>,
  option<string>,
)

let useSearchPostsV2Query: options => ReactQuery.infiniteQueryResult<page>

let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<RescriptAtproto.PostView.t, unit, unit>
