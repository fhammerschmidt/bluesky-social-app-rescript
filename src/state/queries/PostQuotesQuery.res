module Client = RescriptAtproto.Client
type request = {uri: string, limit: float, cursor: option<string>, sort: QuoteQueryCache.sort}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getQuotes: Client.method<request, QuoteQueryCache.page> = "getQuotes"

type options = {quoteSort: QuoteQueryCache.sort, enabled?: bool}

let usePostQuotesQuery = (resolvedUri: option<string>, {quoteSort, ?enabled}: options) => {
  let client = ListQueryContext.useAppviewClient()
  let uri = resolvedUri->Option.getOr("")
  ReactQuery.useInfiniteQuery({
    queryKey: QuoteQueryCache.key(uri, quoteSort),
    queryFn: async ({pageParam}) =>
      await Client.call(client, getQuotes, {uri, limit: 30., cursor: pageParam, sort: quoteSort}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    enabled: uri !== "" && enabled->Option.getOr(true),
    select: QuoteQueryCache.select,
  })
}

type fetchResult<'post> = {
  data?: {pages: array<{posts: array<'post>}>},
  hasNextPage: bool,
  isError: bool,
}

let fetchNextNonEmptyPage = async (fetchNextPage: unit => promise<fetchResult<'post>>) => {
  for _ in 0 to 4 {
    let result = await fetchNextPage()
    let last = result.data->Option.flatMap(data => JsArray.at(data.pages, -1))
    if (
      !result.hasNextPage ||
      result.isError ||
      switch last {
      | None => true
      | Some(last) => last.posts->Array.length > 0
      }
    ) {
      break
    }
  }
}

// TanStack reports the concrete page shape in the resolved pagination result.
@get
external quotesNextPage: ReactQuery.infiniteQueryResult<QuoteQueryCache.page> => unit => promise<
  fetchResult<RescriptAtproto.PostView.t>,
> = "fetchNextPage"
